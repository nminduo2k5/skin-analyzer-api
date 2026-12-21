"""Kiểm license_gate: chữ ký Ed25519 của giấy phép iClever và công tắc LICENSE_REQUIRED.

Dùng cặp khoá sinh lúc chạy test, không dùng khoá thật của app.
"""

import base64
import json
from datetime import datetime, timedelta, timezone

import pytest
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from flask import Flask, jsonify

import license_gate
from license_gate import LicenseConfig, LicenseError, verify_entitlement

NOW = datetime(2026, 12, 21, 3, 0, tzinfo=timezone.utc)


@pytest.fixture(scope="module")
def keys():
    private = Ed25519PrivateKey.generate()
    der = private.public_key().public_bytes(
        serialization.Encoding.DER, serialization.PublicFormat.SubjectPublicKeyInfo
    )
    return private, base64.b64encode(der).decode()


def _cfg(public_b64, **kw):
    return LicenseConfig(required=True, product_id="clever-skincare", public_key_b64=public_b64, **kw)


def _payload(**overrides):
    p = {
        "productId": "clever-skincare",
        "key": "CLEV-FAKE-KEY",
        "customerId": None,
        "hwid": "device-test-001",
        "nonce": "n-1",
        "planType": "trial",
        "planLabel": "Dùng thử 7 ngày",  # có dấu: chữ ký phải tính trên byte UTF-8
        "maxDevices": 1,
        "expiresAt": (NOW + timedelta(days=7)).isoformat().replace("+00:00", "Z"),
        "issuedAt": (NOW - timedelta(hours=1)).isoformat().replace("+00:00", "Z"),
        "graceHours": 72,
    }
    p.update(overrides)
    return json.dumps(p, ensure_ascii=False).encode("utf-8")


def _sign(private, payload_bytes):
    return base64.b64encode(private.sign(payload_bytes)).decode()


def test_valid_entitlement(keys):
    private, public = keys
    body = _payload()
    payload = verify_entitlement(body, _sign(private, body), _cfg(public), NOW)
    assert payload["planLabel"] == "Dùng thử 7 ngày"


def test_accepts_raw_32_byte_public_key(keys):
    # CMS/license server hiển thị khoá 32 byte thô (44 ký tự Base64), không phải DER SPKI.
    private, _ = keys
    raw = private.public_key().public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)
    body = _payload()
    verify_entitlement(body, _sign(private, body), _cfg(base64.b64encode(raw).decode()), NOW)


def test_rejects_garbage_public_key(keys):
    private, _ = keys
    body = _payload()
    with pytest.raises((LicenseError, ValueError)):
        verify_entitlement(body, _sign(private, body), _cfg(base64.b64encode(b"x" * 20).decode()), NOW)


def test_lifetime_and_epoch_millis(keys):
    private, public = keys
    body = _payload(expiresAt=None, issuedAt=int((NOW - timedelta(hours=2)).timestamp() * 1000))
    verify_entitlement(body, _sign(private, body), _cfg(public), NOW)


@pytest.mark.parametrize(
    "overrides, code",
    [
        ({"productId": "app-khac"}, "license_invalid"),
        ({"expiresAt": (NOW - timedelta(minutes=1)).isoformat()}, "license_expired"),
        ({"issuedAt": (NOW - timedelta(hours=80)).isoformat()}, "license_stale"),
        ({"issuedAt": (NOW + timedelta(hours=1)).isoformat()}, "license_invalid"),
        ({"issuedAt": None}, "license_invalid"),
        ({"issuedAt": "không phải ngày"}, "license_invalid"),
    ],
)
def test_rejected_payloads(keys, overrides, code):
    private, public = keys
    body = _payload(**overrides)
    with pytest.raises(LicenseError) as e:
        verify_entitlement(body, _sign(private, body), _cfg(public), NOW)
    assert e.value.code == code


def test_grace_hours_are_capped(keys):
    private, public = keys
    # Payload tự khai ân hạn 10 năm vẫn bị giới hạn ở max_grace_hours.
    body = _payload(graceHours=87600, issuedAt=(NOW - timedelta(hours=200)).isoformat())
    with pytest.raises(LicenseError) as e:
        verify_entitlement(body, _sign(private, body), _cfg(public, max_grace_hours=168), NOW)
    assert e.value.code == "license_stale"


def test_tampered_payload_or_other_key(keys):
    private, public = keys
    body = _payload()
    sig = _sign(private, body)
    with pytest.raises(LicenseError):
        verify_entitlement(body.replace(b"trial", b"lifetime"), sig, _cfg(public), NOW)
    other = Ed25519PrivateKey.generate()
    with pytest.raises(LicenseError):
        verify_entitlement(body, _sign(other, body), _cfg(public), NOW)
    with pytest.raises(LicenseError):
        verify_entitlement(body, "khong-phai-base64!!", _cfg(public), NOW)


# --- Decorator trên một app Flask nhỏ (không nạp mô hình) ---


@pytest.fixture()
def client(keys, monkeypatch):
    app = Flask(__name__)

    @app.route("/analyze", methods=["POST"])
    @license_gate.require_license
    def analyze():
        return jsonify({"success": True})

    with app.test_client() as c:
        yield c


def _headers(private, body):
    return {
        license_gate.HEADER_PAYLOAD: base64.b64encode(body).decode(),
        license_gate.HEADER_SIGNATURE: _sign(private, body),
    }


def test_off_by_default_lets_old_apps_through(client, monkeypatch):
    monkeypatch.setattr(license_gate, "config", LicenseConfig(required=False))
    assert client.post("/analyze", json={}).status_code == 200


def test_required_without_headers(client, keys, monkeypatch):
    monkeypatch.setattr(license_gate, "config", _cfg(keys[1]))
    r = client.post("/analyze", json={})
    assert r.status_code == 403
    assert r.get_json()["code"] == "license_required"


def test_required_with_valid_license(client, keys, monkeypatch):
    private, public = keys
    monkeypatch.setattr(license_gate, "config", _cfg(public))
    issued = datetime.now(timezone.utc) - timedelta(minutes=5)
    body = _payload(issuedAt=issued.isoformat(), expiresAt=(issued + timedelta(days=7)).isoformat())
    r = client.post("/analyze", json={}, headers=_headers(private, body))
    assert r.status_code == 200


def test_required_with_expired_license(client, keys, monkeypatch):
    private, public = keys
    monkeypatch.setattr(license_gate, "config", _cfg(public))
    past = datetime.now(timezone.utc) - timedelta(days=1)
    body = _payload(issuedAt=(past - timedelta(hours=1)).isoformat(), expiresAt=past.isoformat())
    r = client.post("/analyze", json={}, headers=_headers(private, body))
    assert r.status_code == 403
    assert r.get_json()["code"] == "license_expired"


def test_required_but_not_configured_fails_closed(client, monkeypatch):
    monkeypatch.setattr(license_gate, "config", LicenseConfig(required=True, public_key_b64=""))
    r = client.post("/analyze", json={})
    assert r.status_code == 503
    assert r.get_json()["code"] == "license_unavailable"
