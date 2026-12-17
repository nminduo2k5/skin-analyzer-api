"""Kiểm tra API tài khoản và lịch sử (accounts.py).

Mặc định chạy trên SQLite trong bộ nhớ. Chạy trên PostgreSQL:
  TEST_DATABASE_URL=postgresql+psycopg://user@127.0.0.1:5432/db python -m pytest tests/test_accounts.py
"""

import os
import secrets

import pytest
from flask import Flask

import accounts

# Mật khẩu sinh lúc chạy test, không viết cứng trong mã.
PW = secrets.token_urlsafe(12)
PW_NEW = secrets.token_urlsafe(12)
PW_WRONG = secrets.token_urlsafe(12)
PW_SHORT = secrets.token_urlsafe(3)[:4]


@pytest.fixture()
def client():
    app = Flask(__name__)
    app.config["TESTING"] = True
    accounts.init_app(app, os.environ.get("TEST_DATABASE_URL", "sqlite://"))
    accounts.metadata.drop_all(accounts._engine)
    accounts.metadata.create_all(accounts._engine)
    accounts._login_fails.clear()
    with app.test_client() as c:
        yield c


def _register(client, email="an@example.com", password=PW, **extra):
    return client.post("/auth/register", json={"email": email, "password": password, **extra})


def _auth(token):
    return {"Authorization": f"Bearer {token}"}


def _item(item_id="a1b2c3d4e5", score=41, created="2026-12-16T09:00:00.000"):
    return {
        "id": item_id,
        "score": score,
        "total_issues": 3,
        "created_at": created,
        "results": [{"class_id": 5, "name": "Mụn trứng cá", "count": 2}, {"class_id": 6, "name": "Nám", "count": 1}],
    }


def test_register_login_me(client):
    r = _register(client, email="  An@Example.COM ", name="An")
    assert r.status_code == 201
    body = r.get_json()
    assert body["user"]["email"] == "an@example.com"
    assert body["user"]["name"] == "An"
    # Không bao giờ trả mật khẩu hay mã băm, chỉ cờ has_password.
    assert set(body["user"]) == {"id", "email", "name", "skin_type", "birth_year", "has_password"}
    assert PW not in str(body) and "scrypt" not in str(body)

    r = client.post("/auth/login", json={"email": "an@example.com", "password": PW})
    assert r.status_code == 200
    token = r.get_json()["token"]
    assert client.get("/me", headers=_auth(token)).get_json()["user"]["email"] == "an@example.com"


def test_password_is_hashed_and_token_not_stored(client):
    token = _register(client).get_json()["token"]
    with accounts._engine.connect() as conn:
        user = conn.execute(accounts.select(accounts.users)).one()
        session = conn.execute(accounts.select(accounts.sessions)).one()
    assert PW not in user.password_hash
    assert session.token_hash != token


@pytest.mark.parametrize(
    "payload, code",
    [
        ({"email": "khong-phai-email", "password": PW}, "invalid_email"),
        ({"email": "a@b.vn", "password": PW_SHORT}, "weak_password"),
        ({"email": "a@b.vn", "password": 12345678}, "weak_password"),
    ],
)
def test_register_validation(client, payload, code):
    r = client.post("/auth/register", json=payload)
    assert r.status_code == 400
    assert r.get_json()["code"] == code


def test_duplicate_email(client):
    _register(client)
    r = _register(client, email="AN@example.com")
    assert r.status_code == 409
    assert r.get_json()["code"] == "email_taken"


def test_wrong_password_same_message_as_unknown_email(client):
    _register(client)
    a = client.post("/auth/login", json={"email": "an@example.com", "password": PW_WRONG})
    b = client.post("/auth/login", json={"email": "ai@example.com", "password": PW_WRONG})
    assert a.status_code == b.status_code == 401
    assert a.get_json() == b.get_json()


def test_login_lockout_after_repeated_failures(client):
    _register(client)
    for _ in range(accounts.LOGIN_MAX_FAILS):
        client.post("/auth/login", json={"email": "an@example.com", "password": PW_WRONG})
    r = client.post("/auth/login", json={"email": "an@example.com", "password": PW})
    assert r.status_code == 429


def test_requires_token(client):
    assert client.get("/me").status_code == 401
    assert client.get("/history", headers=_auth("token-gia")).status_code == 401


def test_logout_revokes_token(client):
    token = _register(client).get_json()["token"]
    assert client.post("/auth/logout", headers=_auth(token)).status_code == 200
    assert client.get("/me", headers=_auth(token)).status_code == 401


def test_update_profile(client):
    token = _register(client).get_json()["token"]
    r = client.patch("/me", headers=_auth(token), json={"name": " Bình ", "skin_type": "Da dầu", "birth_year": 1998})
    assert r.get_json()["user"] == {
        "id": r.get_json()["user"]["id"],
        "email": "an@example.com",
        "name": "Bình",
        "skin_type": "Da dầu",
        "birth_year": 1998,
        "has_password": True,
    }
    assert client.patch("/me", headers=_auth(token), json={"birth_year": 1800}).status_code == 400
    assert client.patch("/me", headers=_auth(token), json={"birth_year": True}).status_code == 400


def test_sync_merges_and_isolates_users(client):
    a = _register(client).get_json()["token"]
    b = _register(client, email="binh@example.com").get_json()["token"]

    r = client.post("/history/sync", headers=_auth(a), json={"items": [_item("aaaaaaaa01"), _item("aaaaaaaa02", 80)]})
    assert [i["id"] for i in r.get_json()["items"]] == ["aaaaaaaa01", "aaaaaaaa02"]
    assert r.get_json()["items"][0]["results"][0] == {"class_id": 5, "name": "Mụn trứng cá", "count": 2}

    # Máy thứ hai: gửi một mục mới, xoá một mục cũ, nhận lại toàn bộ.
    r = client.post(
        "/history/sync",
        headers=_auth(a),
        json={"items": [_item("aaaaaaaa03", 55, "2026-12-17T08:00:00.000")], "deleted": ["aaaaaaaa02"]},
    )
    assert [i["id"] for i in r.get_json()["items"]] == ["aaaaaaaa03", "aaaaaaaa01"]
    assert r.get_json()["deleted"] == ["aaaaaaaa02"]

    # Máy thứ nhất chưa biết đã xoá, gửi lại mục 02: không được sống lại.
    r = client.post("/history/sync", headers=_auth(a), json={"items": [_item("aaaaaaaa01", 30), _item("aaaaaaaa02")]})
    assert [i["id"] for i in r.get_json()["items"]] == ["aaaaaaaa03", "aaaaaaaa01"]
    assert r.get_json()["items"][1]["score"] == 30
    assert r.get_json()["deleted"] == ["aaaaaaaa02"]

    # Người khác không thấy và không xoá được lịch sử của A.
    assert client.get("/history", headers=_auth(b)).get_json() == {"success": True, "items": [], "deleted": []}
    client.delete("/history/aaaaaaaa01", headers=_auth(b))
    assert len(client.get("/history", headers=_auth(a)).get_json()["items"]) == 2

    assert client.delete("/history/aaaaaaaa01", headers=_auth(a)).status_code == 200
    body = client.get("/history", headers=_auth(a)).get_json()
    assert [i["id"] for i in body["items"]] == ["aaaaaaaa03"]
    assert sorted(body["deleted"]) == ["aaaaaaaa01", "aaaaaaaa02"]


def test_delete_before_upload_is_remembered(client):
    token = _register(client).get_json()["token"]
    r = client.post("/history/sync", headers=_auth(token), json={"deleted": ["bbbbbbbb01"]})
    assert r.get_json()["deleted"] == ["bbbbbbbb01"]
    r = client.post("/history/sync", headers=_auth(token), json={"items": [_item("bbbbbbbb01")]})
    assert r.get_json()["items"] == []


@pytest.mark.parametrize(
    "bad",
    [
        {"id": "x"},
        {"score": 101},
        {"score": True},
        {"created_at": "hôm qua"},
        {"results": [{"class_id": 8, "count": 1}]},
        {"results": "[]"},
        {"image": "không nhận ảnh"},
    ],
)
def test_sync_rejects_invalid_items(client, bad):
    token = _register(client).get_json()["token"]
    item = {**_item(), **bad}
    r = client.post("/history/sync", headers=_auth(token), json={"items": [item]})
    if "image" in bad:
        # Trường lạ bị bỏ qua: máy chủ không bao giờ lưu ảnh.
        assert r.status_code == 200
        assert "image" not in r.get_json()["items"][0]
    else:
        assert r.status_code == 400


def test_change_password_logs_out_other_sessions(client):
    t1 = _register(client).get_json()["token"]
    t2 = client.post("/auth/login", json={"email": "an@example.com", "password": PW}).get_json()["token"]
    r = client.post("/me/password", headers=_auth(t1), json={"current_password": PW_WRONG, "new_password": PW_NEW})
    assert r.status_code == 403
    r = client.post(
        "/me/password", headers=_auth(t1), json={"current_password": PW, "new_password": PW_NEW}
    )
    assert r.status_code == 200
    assert client.get("/me", headers=_auth(t1)).status_code == 200
    assert client.get("/me", headers=_auth(t2)).status_code == 401
    assert client.post("/auth/login", json={"email": "an@example.com", "password": PW_NEW}).status_code == 200


def test_delete_account_removes_everything(client):
    token = _register(client).get_json()["token"]
    client.post("/history/sync", headers=_auth(token), json={"items": [_item()]})
    assert client.delete("/me", headers=_auth(token), json={"password": PW_WRONG}).status_code == 403
    assert client.delete("/me", headers=_auth(token), json={"password": PW}).status_code == 200
    with accounts._engine.connect() as conn:
        for table in (accounts.users, accounts.sessions, accounts.analyses):
            assert conn.execute(accounts.select(table)).all() == []
    # Email được đăng ký lại.
    assert _register(client).status_code == 201


def test_bad_json(client):
    r = client.post("/auth/login", data="không phải json", content_type="application/json")
    assert r.status_code == 400


def test_database_down_returns_503_not_crash():
    app = Flask(__name__)
    accounts.init_app(app, "sqlite:///khong_co_thu_muc_nay/x/clever.db")
    assert accounts.status() == "unavailable"
    r = app.test_client().post("/auth/login", json={"email": "an@example.com", "password": PW})
    assert r.status_code == 503
    assert r.get_json()["code"] == "db_unavailable"


# ---------------------------------------------------------------- Google

CLIENT_ID = "test-web-client.apps.googleusercontent.com"


@pytest.fixture()
def google(monkeypatch):
    """Giả lập Google: token "tok-<sub>" là hợp lệ khi đã được tạo bằng add()."""
    people = {}

    def verify(token):
        if not token.startswith("tok-") or token[4:] not in people:
            raise ValueError("chữ ký sai")
        return people[token[4:]]

    def add(sub, email, **extra):
        people[sub] = {
            "iss": "https://accounts.google.com",
            "aud": CLIENT_ID,
            "sub": sub,
            "email": email,
            "email_verified": True,
            "name": "Minh Anh",
            **extra,
        }
        return f"tok-{sub}"

    monkeypatch.setattr(accounts, "GOOGLE_CLIENT_IDS", [CLIENT_ID])
    monkeypatch.setattr(accounts, "_verify_google_id_token", verify)
    return add


def test_google_creates_account_without_password(client, google):
    tok = google("g-1", "Chi@Gmail.com")
    r = client.post("/auth/google", json={"id_token": tok})
    assert r.status_code == 201
    body = r.get_json()
    assert body["created"] is True
    assert body["user"]["email"] == "chi@gmail.com"
    assert body["user"]["name"] == "Minh Anh"
    assert body["user"]["has_password"] is False
    # Lần sau: đăng nhập lại đúng tài khoản đó.
    again = client.post("/auth/google", json={"id_token": tok}).get_json()
    assert again["created"] is False and again["user"]["id"] == body["user"]["id"]
    # Tài khoản Google không đăng nhập được bằng mật khẩu (kể cả rỗng).
    for pw in ("", PW):
        assert client.post("/auth/login", json={"email": "chi@gmail.com", "password": pw}).status_code == 401


def test_google_links_existing_password_account(client, google):
    user = _register(client, email="an@example.com").get_json()["user"]
    r = client.post("/auth/google", json={"id_token": google("g-2", "an@example.com")})
    assert r.status_code == 200
    body = r.get_json()
    assert body["user"]["id"] == user["id"]
    assert body["user"]["has_password"] is True
    # Cả hai cách đăng nhập đều vào cùng tài khoản.
    login = client.post("/auth/login", json={"email": "an@example.com", "password": PW}).get_json()
    assert login["user"]["id"] == user["id"]


def test_google_rejects_bad_tokens(client, google):
    assert client.post("/auth/google", json={"id_token": "tok-khong-co"}).status_code == 401
    assert client.post("/auth/google", json={}).status_code == 400
    for claims in ({"aud": "client-khac"}, {"email_verified": False}, {"iss": "evil.example"}):
        tok = google(f"g-{len(claims)}-{next(iter(claims))}", "x@gmail.com", **claims)
        r = client.post("/auth/google", json={"id_token": tok})
        assert r.status_code == 401, claims
        assert r.get_json()["code"] == "invalid_google_token"


def test_google_disabled_without_client_ids(client, monkeypatch):
    monkeypatch.setattr(accounts, "GOOGLE_CLIENT_IDS", [])
    r = client.post("/auth/google", json={"id_token": "tok-x"})
    assert r.status_code == 503
    assert r.get_json()["code"] == "google_disabled"


def test_google_user_sets_password_and_deletes(client, google):
    tok = client.post("/auth/google", json={"id_token": google("g-3", "binh@gmail.com")}).get_json()["token"]
    # Đặt mật khẩu lần đầu không cần mật khẩu cũ, sau đó đăng nhập bằng email được.
    assert client.post("/me/password", headers=_auth(tok), json={"new_password": PW}).status_code == 200
    assert client.get("/me", headers=_auth(tok)).get_json()["user"]["has_password"] is True
    assert client.post("/auth/login", json={"email": "binh@gmail.com", "password": PW}).status_code == 200
    # Đã có mật khẩu: đổi lần sau phải nhập mật khẩu cũ.
    assert client.post("/me/password", headers=_auth(tok), json={"new_password": PW_NEW}).status_code == 403


def test_google_only_account_delete_needs_confirm(client, google):
    tok = client.post("/auth/google", json={"id_token": google("g-4", "cuc@gmail.com")}).get_json()["token"]
    r = client.delete("/me", headers=_auth(tok), json={})
    assert r.status_code == 400 and r.get_json()["code"] == "confirm_required"
    assert client.delete("/me", headers=_auth(tok), json={"confirm": "DELETE"}).status_code == 200
    with accounts._engine.connect() as conn:
        assert conn.execute(accounts.select(accounts.identities)).all() == []
        assert conn.execute(accounts.select(accounts.users)).all() == []
