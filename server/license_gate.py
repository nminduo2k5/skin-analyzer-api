"""Kiểm license iClever trước khi phân tích ảnh.

App lấy "giấy phép" (entitlement) từ license server của iClever
(https://license.iclever.vn/api/v1/client: activate-trial, activate-key, heartbeat).
Giấy phép gồm payloadJson và chữ ký Ed25519 do license server ký bằng khoá riêng
của app. Máy chủ này KHÔNG gọi license server: chỉ kiểm chữ ký bằng public key
của app, kiểm đúng app, còn hạn và còn mới (app phải heartbeat định kỳ).

App gửi kèm mỗi yêu cầu /analyze:
  X-License-Payload    base64 của đúng các byte UTF-8 của payloadJson (không parse rồi
                       stringify lại, vì chữ ký tính trên byte gốc)
  X-License-Signature  chữ ký Base64 nhận từ license server

Biến môi trường:
  LICENSE_REQUIRED          1/true: bắt buộc có giấy phép hợp lệ mới phân tích.
                            Mặc định tắt để bản app cũ vẫn chạy (bật sau khi phát hành bản mới).
  LICENSE_PRODUCT_ID        slug app trên CMS (mặc định clever-skincare)
  LICENSE_PUBLIC_KEY        public key Ed25519 của app, Base64 (lấy trên CMS sau khi app
                            được duyệt). CMS/license server hiển thị khoá 32 byte thô
                            (44 ký tự); dạng DER SPKI (60 ký tự) cũng được. Không phải bí mật.
  LICENSE_DEFAULT_GRACE_HOURS  thời gian giấy phép còn được tin kể từ issuedAt khi
                            payload không ghi graceHours (mặc định 72)
  LICENSE_MAX_GRACE_HOURS   trần của graceHours (mặc định 168 = 7 ngày)

Giới hạn đã biết: giấy phép không gắn với thiết bị ở phía máy chủ này (hwid chỉ app
kiểm), nên một giấy phép bị sao chép vẫn dùng được cho tới khi hết hạn/hết ân hạn.
"""

from __future__ import annotations

import base64
import binascii
import functools
import json
import logging
import os
from dataclasses import dataclass
from datetime import datetime, timezone

from flask import jsonify, request

log = logging.getLogger("skin-api.license")

HEADER_PAYLOAD = "X-License-Payload"
HEADER_SIGNATURE = "X-License-Signature"

# Cho phép đồng hồ lệch một chút giữa license server và máy chủ này.
CLOCK_SKEW_SECONDS = 300


def _truthy(value: str | None) -> bool:
    return (value or "").strip().lower() in ("1", "true", "yes", "on")


@dataclass
class LicenseConfig:
    required: bool = False
    product_id: str = "clever-skincare"
    public_key_b64: str = ""
    default_grace_hours: float = 72
    max_grace_hours: float = 168

    @classmethod
    def from_env(cls) -> "LicenseConfig":
        return cls(
            required=_truthy(os.environ.get("LICENSE_REQUIRED")),
            product_id=os.environ.get("LICENSE_PRODUCT_ID", "clever-skincare").strip(),
            public_key_b64=os.environ.get("LICENSE_PUBLIC_KEY", "").strip(),
            default_grace_hours=float(os.environ.get("LICENSE_DEFAULT_GRACE_HOURS", "72")),
            max_grace_hours=float(os.environ.get("LICENSE_MAX_GRACE_HOURS", "168")),
        )

    @property
    def configured(self) -> bool:
        return bool(self.product_id and self.public_key_b64)


config = LicenseConfig.from_env()
_key_cache: dict[str, object] = {}


class LicenseError(Exception):
    """Giấy phép không dùng được. code là mã máy đọc được, gửi về app."""

    def __init__(self, code: str, message: str):
        super().__init__(message)
        self.code = code
        self.message = message


def _load_public_key(b64: str):
    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
    from cryptography.hazmat.primitives.serialization import load_der_public_key

    key = _key_cache.get(b64)
    if key is None:
        raw = base64.b64decode(b64, validate=True)
        # license.iclever.vn trả khoá Ed25519 32 byte thô; tài liệu ghi DER SPKI. Nhận cả hai.
        if len(raw) == 32:
            key = Ed25519PublicKey.from_public_bytes(raw)
        else:
            key = load_der_public_key(raw)
            if not isinstance(key, Ed25519PublicKey):
                raise ValueError("LICENSE_PUBLIC_KEY không phải khoá Ed25519")
        _key_cache[b64] = key
    return key


def _parse_time(value) -> datetime | None:
    """issuedAt/expiresAt: chuỗi ISO 8601 hoặc số (giây hoặc mili giây). None nếu trống."""
    if value is None or value == "":
        return None
    if isinstance(value, bool):
        raise ValueError("thời gian không hợp lệ")
    if isinstance(value, (int, float)):
        seconds = value / 1000 if value > 1e11 else value
        return datetime.fromtimestamp(seconds, tz=timezone.utc)
    if isinstance(value, str):
        dt = datetime.fromisoformat(value.strip().replace("Z", "+00:00"))
        return dt if dt.tzinfo else dt.replace(tzinfo=timezone.utc)
    raise ValueError("thời gian không hợp lệ")


def verify_entitlement(payload_bytes: bytes, signature_b64: str, cfg: LicenseConfig, now: datetime | None = None) -> dict:
    """Kiểm chữ ký và nội dung giấy phép. Trả payload đã parse, lỗi thì raise LicenseError."""
    from cryptography.exceptions import InvalidSignature

    now = now or datetime.now(timezone.utc)
    try:
        signature = base64.b64decode(signature_b64, validate=True)
        _load_public_key(cfg.public_key_b64).verify(signature, payload_bytes)
    except (InvalidSignature, binascii.Error, ValueError):
        raise LicenseError("license_invalid", "Giấy phép không hợp lệ")

    try:
        payload = json.loads(payload_bytes.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError):
        raise LicenseError("license_invalid", "Giấy phép không hợp lệ")
    if not isinstance(payload, dict):
        raise LicenseError("license_invalid", "Giấy phép không hợp lệ")

    if payload.get("productId") != cfg.product_id:
        raise LicenseError("license_invalid", "Giấy phép không thuộc ứng dụng này")

    try:
        issued_at = _parse_time(payload.get("issuedAt"))
        expires_at = _parse_time(payload.get("expiresAt"))
    except (ValueError, OverflowError, OSError):
        raise LicenseError("license_invalid", "Giấy phép không hợp lệ")
    if issued_at is None:
        raise LicenseError("license_invalid", "Giấy phép không hợp lệ")

    if expires_at is not None and expires_at <= now:
        raise LicenseError("license_expired", "Giấy phép đã hết hạn")

    grace = payload.get("graceHours")
    if not isinstance(grace, (int, float)) or isinstance(grace, bool) or grace <= 0:
        grace = cfg.default_grace_hours
    grace = min(float(grace), cfg.max_grace_hours)
    age = (now - issued_at).total_seconds()
    if age < -CLOCK_SKEW_SECONDS:
        raise LicenseError("license_invalid", "Giấy phép không hợp lệ")
    if age > grace * 3600:
        raise LicenseError("license_stale", "Cần kết nối để làm mới giấy phép")

    return payload


def check_request(cfg: LicenseConfig | None = None):
    """Kiểm giấy phép của request hiện tại. Trả None nếu cho qua, hoặc response lỗi."""
    cfg = cfg or config
    if not cfg.required:
        return None
    if not cfg.configured:
        # Bật bắt buộc mà thiếu cấu hình: từ chối thay vì mở cho tất cả.
        log.error("LICENSE_REQUIRED bật nhưng thiếu LICENSE_PRODUCT_ID/LICENSE_PUBLIC_KEY")
        return _license_error("license_unavailable", "Dịch vụ cấp phép chưa sẵn sàng", 503)

    payload_b64 = request.headers.get(HEADER_PAYLOAD, "").strip()
    signature_b64 = request.headers.get(HEADER_SIGNATURE, "").strip()
    if not payload_b64 or not signature_b64:
        return _license_error("license_required", "Cần dùng thử hoặc kích hoạt key để phân tích", 403)

    try:
        payload_bytes = base64.b64decode(payload_b64, validate=True)
    except (binascii.Error, ValueError):
        return _license_error("license_invalid", "Giấy phép không hợp lệ", 403)

    try:
        verify_entitlement(payload_bytes, signature_b64, cfg)
    except LicenseError as e:
        return _license_error(e.code, e.message, 403)
    return None


def require_license(view):
    """Decorator cho route cần giấy phép (đặt dưới @app.route)."""

    @functools.wraps(view)
    def wrapper(*args, **kwargs):
        denied = check_request()
        if denied is not None:
            return denied
        return view(*args, **kwargs)

    return wrapper


def status() -> dict:
    """Trạng thái cho /health (không lộ public key)."""
    return {"required": config.required, "product_id": config.product_id, "configured": config.configured}


def _license_error(code: str, message: str, http_status: int):
    return jsonify({"success": False, "error": message, "code": code}), http_status
