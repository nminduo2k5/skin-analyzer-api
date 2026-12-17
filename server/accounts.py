"""Tài khoản người dùng và lịch sử phân tích của Clever Skincare.

Máy chủ chỉ lưu KẾT QUẢ (điểm, loại vấn đề, số vùng, thời điểm) và hồ sơ (tên,
loại da, năm sinh). Ảnh khuôn mặt không bao giờ được gửi tới các API này: ảnh
chỉ nằm trên điện thoại.

Biến môi trường:
  DATABASE_URL   chuỗi kết nối SQLAlchemy. Bản phát hành dùng PostgreSQL, ví dụ
                 postgresql+psycopg://clever:MAT_KHAU@127.0.0.1:5432/clever_skincare
                 Để trống: dùng SQLite tại server/data/clever_skincare.db (chỉ để chạy thử).
  SESSION_DAYS   số ngày một lần đăng nhập còn hiệu lực (mặc định 90)
  GOOGLE_CLIENT_IDS  các OAuth client ID (cách nhau bởi dấu phẩy) được chấp nhận làm
                 "aud" của ID token Google: client "Web application" dùng làm
                 serverClientId trong app (và client iOS nếu có). Để trống: tắt
                 đăng nhập Google (/auth/google trả 503).

API (JSON; các API cần đăng nhập gửi header "Authorization: Bearer <token>"):
  POST   /auth/register   {email, password, name?}         -> 201 {token, user}
  POST   /auth/login      {email, password}                -> {token, user}
  POST   /auth/google     {id_token}                       -> {token, user, created}
         Đăng nhập bằng Google. Email Google đã xác minh trùng tài khoản có sẵn thì
         gộp vào tài khoản đó; chưa có thì tạo tài khoản mới (không có mật khẩu).
  POST   /auth/logout                                      -> {}
  GET    /me                                               -> {user}
  PATCH  /me              {name?, skin_type?, birth_year?} -> {user}
  POST   /me/password     {current_password, new_password} -> {}   (đăng xuất mọi máy khác)
         Tài khoản chưa có mật khẩu (chỉ đăng nhập Google) thì không cần current_password.
  DELETE /me              {password} | {confirm: "DELETE"} -> {}   (xoá tài khoản và toàn bộ lịch sử)
         confirm chỉ dùng cho tài khoản chưa có mật khẩu.
  GET    /history                                          -> {items, deleted}
  POST   /history/sync    {items: [...], deleted: [id...]} -> {items, deleted}
         Gộp lịch sử: ghi các mục gửi lên, đánh dấu xoá các mục trong deleted.
         Trả về toàn bộ lịch sử còn lại và mã các mục đã xoá (để máy khác xoá theo);
         mục đã xoá gửi lên lại sẽ bị bỏ qua.
  DELETE /history/<id>                                     -> {}

Lỗi trả về {"success": false, "code": "...", "error": "thông báo tiếng Việt"}.
"""

import hashlib
import json
import logging
import os
import re
import secrets
import threading
import time
import uuid
from datetime import datetime

from flask import Blueprint, g, jsonify, request
from sqlalchemy import (
    Column,
    Integer,
    MetaData,
    PrimaryKeyConstraint,
    String,
    Table,
    Text,
    create_engine,
    delete,
    insert,
    select,
    update,
)
from sqlalchemy.exc import IntegrityError, SQLAlchemyError
from sqlalchemy.pool import StaticPool
from werkzeug.security import check_password_hash, generate_password_hash

log = logging.getLogger("skin-api.accounts")

SESSION_DAYS = int(os.environ.get("SESSION_DAYS", "90"))
GOOGLE_CLIENT_IDS = [c.strip() for c in os.environ.get("GOOGLE_CLIENT_IDS", "").split(",") if c.strip()]
GOOGLE_ISSUERS = ("accounts.google.com", "https://accounts.google.com")
NUM_CLASSES = 8

# Chống dò mật khẩu: quá LOGIN_MAX_FAILS lần sai trong LOGIN_WINDOW giây thì khoá email đó.
LOGIN_MAX_FAILS = 5
LOGIN_WINDOW = 15 * 60
SYNC_MAX_ITEMS = 1000

EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
ITEM_ID_RE = re.compile(r"^[A-Za-z0-9_-]{8,64}$")

metadata = MetaData()

users = Table(
    "users",
    metadata,
    Column("id", String(36), primary_key=True),
    Column("email", String(254), nullable=False, unique=True),
    Column("password_hash", String(255), nullable=False),
    Column("name", String(100), nullable=False, default=""),
    Column("skin_type", String(50)),
    Column("birth_year", Integer),
    Column("created_at", Integer, nullable=False),
)

# Tài khoản ngoài (Google) gắn với người dùng. Bảng riêng để không phải sửa bảng
# users đang có dữ liệu. Người dùng chỉ đăng nhập Google có password_hash = "".
identities = Table(
    "identities",
    metadata,
    Column("provider", String(20), nullable=False),
    Column("subject", String(255), nullable=False),
    Column("user_id", String(36), nullable=False, index=True),
    Column("created_at", Integer, nullable=False),
    PrimaryKeyConstraint("provider", "subject"),
)

sessions = Table(
    "sessions",
    metadata,
    # Chỉ lưu SHA-256 của token: lộ cơ sở dữ liệu cũng không dùng được token.
    Column("token_hash", String(64), primary_key=True),
    Column("user_id", String(36), nullable=False, index=True),
    Column("created_at", Integer, nullable=False),
    Column("expires_at", Integer, nullable=False),
)

analyses = Table(
    "analyses",
    metadata,
    Column("user_id", String(36), nullable=False),
    # Mã do ứng dụng sinh ra, giữ nguyên giữa các máy để đồng bộ không bị trùng.
    Column("id", String(64), nullable=False),
    Column("score", Integer, nullable=False),
    Column("total_issues", Integer, nullable=False),
    Column("results", Text, nullable=False),
    Column("created_at", String(40), nullable=False),
    Column("updated_at", Integer, nullable=False),
    # 1 = đã xoá. Giữ dấu để máy khác biết mà xoá theo, không gửi ngược lên.
    Column("deleted", Integer, nullable=False, default=0),
    PrimaryKeyConstraint("user_id", "id"),
)

bp = Blueprint("accounts", __name__)

_engine = None
_ready = False
_init_lock = threading.Lock()
_fail_lock = threading.Lock()
_login_fails = {}


class ApiError(Exception):
    def __init__(self, status, code, message):
        super().__init__(message)
        self.status = status
        self.code = code
        self.message = message


def _default_url():
    data_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")
    os.makedirs(data_dir, exist_ok=True)
    return "sqlite:///" + os.path.join(data_dir, "clever_skincare.db").replace("\\", "/")


def init_app(app, url=None):
    """Gắn các API tài khoản vào app. Lỗi cơ sở dữ liệu không làm hỏng /analyze."""
    global _engine, _ready
    url = url or _default_url()
    _ready = False
    kwargs = {"pool_pre_ping": True}
    if url.startswith("sqlite"):
        kwargs["connect_args"] = {"check_same_thread": False}
        if url in ("sqlite://", "sqlite:///:memory:"):
            kwargs["poolclass"] = StaticPool
    _engine = create_engine(url, **kwargs)
    app.register_blueprint(bp)
    _ensure_ready()
    log.info("Cơ sở dữ liệu tài khoản: %s", _engine.url.render_as_string(hide_password=True))


def _ensure_ready():
    """Tạo bảng nếu chưa có. Thử lại ở yêu cầu sau nếu cơ sở dữ liệu chưa chạy."""
    global _ready
    if _ready:
        return True
    with _init_lock:
        if not _ready:
            try:
                metadata.create_all(_engine)
                _ready = True
            except SQLAlchemyError:
                log.exception("Không kết nối được cơ sở dữ liệu tài khoản")
    return _ready


def status():
    if _engine is None:
        return "disabled"
    return "ok" if _ensure_ready() else "unavailable"


# ---------------------------------------------------------------- tiện ích


@bp.errorhandler(ApiError)
def _api_error(e):
    return jsonify({"success": False, "code": e.code, "error": e.message}), e.status


@bp.errorhandler(SQLAlchemyError)
def _db_error(_):
    log.exception("Lỗi cơ sở dữ liệu")
    return (
        jsonify({"success": False, "code": "db_unavailable", "error": "Máy chủ tài khoản đang gặp sự cố, vui lòng thử lại sau."}),
        503,
    )


@bp.before_request
def _check_db():
    if not _ensure_ready():
        raise ApiError(503, "db_unavailable", "Máy chủ tài khoản đang gặp sự cố, vui lòng thử lại sau.")


def _ok(status=200, **data):
    return jsonify({"success": True, **data}), status


def _body():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        raise ApiError(400, "bad_request", "Dữ liệu gửi lên không hợp lệ.")
    return data


def _now():
    return int(time.time())


def _hash_token(token):
    return hashlib.sha256(token.encode()).hexdigest()


def _normalize_email(raw):
    email = raw.strip().lower() if isinstance(raw, str) else ""
    if len(email) > 254 or not EMAIL_RE.match(email):
        raise ApiError(400, "invalid_email", "Email không hợp lệ.")
    return email


def _check_password_rules(password):
    if not isinstance(password, str) or not 8 <= len(password) <= 128:
        raise ApiError(400, "weak_password", "Mật khẩu cần từ 8 đến 128 ký tự.")


def _user_json(row):
    return {
        "id": row.id,
        "email": row.email,
        "name": row.name or "",
        "skin_type": row.skin_type,
        "birth_year": row.birth_year,
        "has_password": bool(row.password_hash),
    }


def _password_ok(row, password):
    # Tài khoản chỉ đăng nhập Google không có mật khẩu: không mật khẩu nào khớp.
    return bool(row.password_hash) and isinstance(password, str) and check_password_hash(row.password_hash, password)


def _new_session(conn, user_id):
    token = secrets.token_urlsafe(32)
    now = _now()
    conn.execute(
        insert(sessions).values(
            token_hash=_hash_token(token), user_id=user_id, created_at=now, expires_at=now + SESSION_DAYS * 86400
        )
    )
    return token


def _bearer_token():
    header = request.headers.get("Authorization", "")
    if header.startswith("Bearer ") and header[7:].strip():
        return header[7:].strip()
    return None


def _current_user(conn):
    token = _bearer_token()
    if token:
        row = conn.execute(
            select(users)
            .join(sessions, sessions.c.user_id == users.c.id)
            .where(sessions.c.token_hash == _hash_token(token), sessions.c.expires_at > _now())
        ).first()
        if row is not None:
            g.token_hash = _hash_token(token)
            return row
    raise ApiError(401, "unauthorized", "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.")


def _too_many_fails(email):
    cutoff = time.time() - LOGIN_WINDOW
    with _fail_lock:
        fails = [t for t in _login_fails.get(email, []) if t > cutoff]
        _login_fails[email] = fails
        return len(fails) >= LOGIN_MAX_FAILS


def _record_fail(email):
    with _fail_lock:
        _login_fails.setdefault(email, []).append(time.time())


def _clear_fails(email):
    with _fail_lock:
        _login_fails.pop(email, None)


# ---------------------------------------------------------------- tài khoản


@bp.route("/auth/register", methods=["POST"])
def register():
    data = _body()
    email = _normalize_email(data.get("email"))
    password = data.get("password")
    _check_password_rules(password)
    name = _clean_name(data.get("name", ""))
    user_id = str(uuid.uuid4())
    try:
        with _engine.begin() as conn:
            conn.execute(
                insert(users).values(
                    id=user_id,
                    email=email,
                    password_hash=generate_password_hash(password),
                    name=name,
                    created_at=_now(),
                )
            )
            token = _new_session(conn, user_id)
            row = conn.execute(select(users).where(users.c.id == user_id)).one()
    except IntegrityError:
        raise ApiError(409, "email_taken", "Email này đã được đăng ký. Hãy đăng nhập.") from None
    return _ok(201, token=token, user=_user_json(row))


@bp.route("/auth/login", methods=["POST"])
def login():
    data = _body()
    email = _normalize_email(data.get("email"))
    password = data.get("password")
    if _too_many_fails(email):
        raise ApiError(429, "rate_limited", "Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau 15 phút.")
    with _engine.begin() as conn:
        row = conn.execute(select(users).where(users.c.email == email)).first()
        if row is None or not _password_ok(row, password):
            _record_fail(email)
            raise ApiError(401, "invalid_credentials", "Email hoặc mật khẩu không đúng.")
        _clear_fails(email)
        conn.execute(delete(sessions).where(sessions.c.expires_at <= _now()))
        token = _new_session(conn, row.id)
    return _ok(token=token, user=_user_json(row))


_google_session = None


def _verify_google_id_token(token):
    """Kiểm tra chữ ký, hạn dùng, nơi cấp của ID token Google; trả về các claim."""
    global _google_session
    import google.auth.transport.requests
    import requests
    from google.oauth2 import id_token

    if _google_session is None:
        _google_session = requests.Session()
    return id_token.verify_oauth2_token(token, google.auth.transport.requests.Request(session=_google_session))


@bp.route("/auth/google", methods=["POST"])
def login_google():
    if not GOOGLE_CLIENT_IDS:
        raise ApiError(503, "google_disabled", "Đăng nhập bằng Google chưa được bật.")
    token = _body().get("id_token")
    if not isinstance(token, str) or not token or len(token) > 4096:
        raise ApiError(400, "bad_request", "Thiếu thông tin đăng nhập Google.")
    try:
        claims = _verify_google_id_token(token)
    except ValueError:
        raise ApiError(401, "invalid_google_token", "Không xác minh được tài khoản Google. Vui lòng thử lại.") from None
    except Exception:  # Không tải được khoá công khai của Google (mạng, DNS...).
        log.exception("Không kiểm tra được ID token Google")
        raise ApiError(503, "google_unavailable", "Chưa kết nối được Google. Vui lòng thử lại sau.") from None
    if (
        claims.get("aud") not in GOOGLE_CLIENT_IDS
        or claims.get("iss") not in GOOGLE_ISSUERS
        or not claims.get("sub")
        or claims.get("email_verified") is not True
    ):
        raise ApiError(401, "invalid_google_token", "Không xác minh được tài khoản Google. Vui lòng thử lại.")
    subject = str(claims["sub"])
    email = _normalize_email(claims.get("email"))
    created = False
    with _engine.begin() as conn:
        link = conn.execute(
            select(identities.c.user_id).where(identities.c.provider == "google", identities.c.subject == subject)
        ).first()
        row = conn.execute(select(users).where(users.c.id == link.user_id)).first() if link else None
        if row is None:
            # Email đã được Google xác minh: gộp vào tài khoản có cùng email nếu có.
            row = conn.execute(select(users).where(users.c.email == email)).first()
            if row is None:
                user_id = str(uuid.uuid4())
                name = claims.get("name") if isinstance(claims.get("name"), str) else ""
                conn.execute(
                    insert(users).values(
                        id=user_id, email=email, password_hash="", name=_clean_name(name[:100]), created_at=_now()
                    )
                )
                row = conn.execute(select(users).where(users.c.id == user_id)).one()
                created = True
            if link is not None:
                conn.execute(
                    delete(identities).where(identities.c.provider == "google", identities.c.subject == subject)
                )
            conn.execute(
                insert(identities).values(provider="google", subject=subject, user_id=row.id, created_at=_now())
            )
        conn.execute(delete(sessions).where(sessions.c.expires_at <= _now()))
        token = _new_session(conn, row.id)
    return _ok(201 if created else 200, token=token, user=_user_json(row), created=created)


@bp.route("/auth/logout", methods=["POST"])
def logout():
    with _engine.begin() as conn:
        _current_user(conn)
        conn.execute(delete(sessions).where(sessions.c.token_hash == g.token_hash))
    return _ok()


@bp.route("/me", methods=["GET"])
def me():
    with _engine.connect() as conn:
        row = _current_user(conn)
    return _ok(user=_user_json(row))


def _clean_name(raw):
    if not isinstance(raw, str):
        raise ApiError(400, "bad_request", "Tên không hợp lệ.")
    return raw.strip()[:100]


@bp.route("/me", methods=["PATCH"])
def update_me():
    data = _body()
    values = {}
    if "name" in data:
        values["name"] = _clean_name(data["name"])
    if "skin_type" in data:
        skin = data["skin_type"]
        if skin is not None and (not isinstance(skin, str) or len(skin) > 50):
            raise ApiError(400, "bad_request", "Loại da không hợp lệ.")
        values["skin_type"] = skin or None
    if "birth_year" in data:
        year = data["birth_year"]
        if year is not None and (
            not isinstance(year, int) or isinstance(year, bool) or not 1900 <= year <= datetime.now().year
        ):
            raise ApiError(400, "bad_request", "Năm sinh không hợp lệ.")
        values["birth_year"] = year
    with _engine.begin() as conn:
        row = _current_user(conn)
        if values:
            conn.execute(update(users).where(users.c.id == row.id).values(**values))
            row = conn.execute(select(users).where(users.c.id == row.id)).one()
    return _ok(user=_user_json(row))


@bp.route("/me/password", methods=["POST"])
def change_password():
    data = _body()
    new_password = data.get("new_password")
    _check_password_rules(new_password)
    with _engine.begin() as conn:
        row = _current_user(conn)
        # Tài khoản chỉ đăng nhập Google được đặt mật khẩu lần đầu mà không cần mật khẩu cũ.
        if row.password_hash and not _password_ok(row, data.get("current_password")):
            raise ApiError(403, "invalid_credentials", "Mật khẩu hiện tại không đúng.")
        conn.execute(
            update(users).where(users.c.id == row.id).values(password_hash=generate_password_hash(new_password))
        )
        # Đăng xuất mọi máy khác, giữ phiên đang dùng.
        conn.execute(delete(sessions).where(sessions.c.user_id == row.id, sessions.c.token_hash != g.token_hash))
    return _ok()


@bp.route("/me", methods=["DELETE"])
def delete_me():
    data = _body()
    with _engine.begin() as conn:
        row = _current_user(conn)
        if row.password_hash:
            if not _password_ok(row, data.get("password")):
                raise ApiError(403, "invalid_credentials", "Mật khẩu không đúng.")
        elif data.get("confirm") != "DELETE":
            raise ApiError(400, "confirm_required", "Vui lòng xác nhận xoá tài khoản.")
        conn.execute(delete(analyses).where(analyses.c.user_id == row.id))
        conn.execute(delete(identities).where(identities.c.user_id == row.id))
        conn.execute(delete(sessions).where(sessions.c.user_id == row.id))
        conn.execute(delete(users).where(users.c.id == row.id))
    log.info("Đã xoá tài khoản %s", row.id)
    return _ok()


# ---------------------------------------------------------------- lịch sử


def _parse_item(raw):
    """Kiểm tra một mục lịch sử từ ứng dụng. Trả về dict sẵn sàng ghi."""
    if not isinstance(raw, dict):
        raise ApiError(400, "bad_request", "Mục lịch sử không hợp lệ.")
    item_id = raw.get("id")
    score = raw.get("score")
    total = raw.get("total_issues")
    created = raw.get("created_at")
    results = raw.get("results")
    valid = (
        isinstance(item_id, str)
        and ITEM_ID_RE.match(item_id)
        and _is_int(score, 0, 100)
        and _is_int(total, 0, 100_000)
        and isinstance(created, str)
        and len(created) <= 40
        and isinstance(results, list)
        and len(results) <= NUM_CLASSES
    )
    if valid:
        try:
            datetime.fromisoformat(created.replace("Z", "+00:00"))
        except ValueError:
            valid = False
    clean = []
    if valid:
        for r in results:
            if not (
                isinstance(r, dict)
                and _is_int(r.get("class_id"), 0, NUM_CLASSES - 1)
                and _is_int(r.get("count"), 0, 100_000)
                and isinstance(r.get("name", ""), str)
            ):
                valid = False
                break
            clean.append({"class_id": r["class_id"], "name": r.get("name", "")[:50], "count": r["count"]})
    if not valid:
        raise ApiError(400, "bad_request", "Mục lịch sử không hợp lệ.")
    return {
        "id": item_id,
        "score": score,
        "total_issues": total,
        "created_at": created,
        "results": json.dumps(clean, ensure_ascii=False),
    }


def _is_int(value, lo, hi):
    return isinstance(value, int) and not isinstance(value, bool) and lo <= value <= hi


def _item_json(row):
    return {
        "id": row.id,
        "score": row.score,
        "total_issues": row.total_issues,
        "results": json.loads(row.results),
        "created_at": row.created_at,
    }


def _snapshot(conn, user_id):
    rows = conn.execute(
        select(analyses).where(analyses.c.user_id == user_id).order_by(analyses.c.created_at.desc())
    ).all()
    return {
        "items": [_item_json(r) for r in rows if not r.deleted],
        "deleted": [r.id for r in rows if r.deleted],
    }


def _mark_deleted(conn, user_id, ids):
    now = _now()
    existing = set(
        conn.execute(select(analyses.c.id).where(analyses.c.user_id == user_id, analyses.c.id.in_(ids))).scalars()
    )
    conn.execute(
        update(analyses)
        .where(analyses.c.user_id == user_id, analyses.c.id.in_(ids))
        .values(deleted=1, results="[]", score=0, total_issues=0, updated_at=now)
    )
    for item_id in set(ids) - existing:
        conn.execute(
            insert(analyses).values(
                user_id=user_id, id=item_id, score=0, total_issues=0, results="[]",
                created_at="", updated_at=now, deleted=1,
            )
        )


@bp.route("/history", methods=["GET"])
def history():
    with _engine.connect() as conn:
        row = _current_user(conn)
        return _ok(**_snapshot(conn, row.id))


@bp.route("/history/sync", methods=["POST"])
def sync_history():
    """Gộp lịch sử trên máy với máy chủ: ghi các mục gửi lên, xoá các mục đã xoá trên máy."""
    data = _body()
    raw_items = data.get("items", [])
    deleted = data.get("deleted", [])
    if not isinstance(raw_items, list) or not isinstance(deleted, list):
        raise ApiError(400, "bad_request", "Dữ liệu gửi lên không hợp lệ.")
    if len(raw_items) > SYNC_MAX_ITEMS or len(deleted) > SYNC_MAX_ITEMS:
        raise ApiError(413, "too_many_items", "Quá nhiều mục trong một lần đồng bộ.")
    if not all(isinstance(d, str) and ITEM_ID_RE.match(d) for d in deleted):
        raise ApiError(400, "bad_request", "Dữ liệu gửi lên không hợp lệ.")
    items = {i["id"]: i for i in map(_parse_item, raw_items)}

    with _engine.begin() as conn:
        row = _current_user(conn)
        if deleted:
            _mark_deleted(conn, row.id, sorted(set(deleted)))
        if items:
            existing = dict(
                conn.execute(
                    select(analyses.c.id, analyses.c.deleted).where(
                        analyses.c.user_id == row.id, analyses.c.id.in_(list(items))
                    )
                ).all()
            )
            now = _now()
            for item_id, item in items.items():
                if existing.get(item_id):
                    continue  # đã xoá ở máy khác: không cho sống lại
                if item_id in existing:
                    conn.execute(
                        update(analyses)
                        .where(analyses.c.user_id == row.id, analyses.c.id == item_id)
                        .values(**{k: v for k, v in item.items() if k != "id"}, updated_at=now)
                    )
                else:
                    conn.execute(insert(analyses).values(user_id=row.id, updated_at=now, **item))
        return _ok(**_snapshot(conn, row.id))


@bp.route("/history/<item_id>", methods=["DELETE"])
def delete_history_item(item_id):
    with _engine.begin() as conn:
        row = _current_user(conn)
        if not ITEM_ID_RE.match(item_id):
            raise ApiError(400, "bad_request", "Mã lịch sử không hợp lệ.")
        _mark_deleted(conn, row.id, [item_id])
    return _ok()

