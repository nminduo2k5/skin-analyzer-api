"""Kiểm tra hợp đồng API mà ứng dụng di động dựa vào.

Mô hình YOLO và OpenCV được thay bằng bản giả để chạy nhanh, không cần torch
hay tệp trọng số.
"""

import base64
import io
import sys
import types

import numpy as np
import pytest
from PIL import Image


class _FakeBox:
    def __init__(self, cls):
        self.cls = [cls]


class _FakeResult:
    def __init__(self, classes):
        self.boxes = [_FakeBox(c) for c in classes]

    def plot(self):
        return np.zeros((8, 8, 3), dtype=np.uint8)


class _FakeYOLO:
    detections = [5, 5, 6, 99]  # 99: lớp ngoài danh sách, phải bị bỏ qua
    fail = False

    def __init__(self, path):
        self.path = path

    def predict(self, **kwargs):
        if _FakeYOLO.fail:
            raise RuntimeError("bí mật nội bộ")
        return [_FakeResult(_FakeYOLO.detections)]


@pytest.fixture(scope="module")
def client():
    sys.modules["ultralytics"] = types.SimpleNamespace(YOLO=_FakeYOLO)
    sys.modules["cv2"] = types.SimpleNamespace(COLOR_BGR2RGB=4, cvtColor=lambda img, code: img)
    import api_server

    api_server.app.config["TESTING"] = True
    with api_server.app.test_client() as c:
        yield c


def _jpeg_b64():
    buf = io.BytesIO()
    Image.new("RGB", (32, 24), (200, 150, 120)).save(buf, format="JPEG")
    return base64.b64encode(buf.getvalue()).decode()


def test_health(client):
    r = client.get("/health")
    assert r.status_code == 200
    assert r.get_json() == {"status": "ok"}


def test_analyze_response_shape(client):
    _FakeYOLO.fail = False
    r = client.post("/analyze", json={"image": _jpeg_b64()})
    assert r.status_code == 200
    body = r.get_json()
    assert body["success"] is True
    assert body["total_issues"] == 3
    assert body["score"] == 94
    assert body["results"] == [
        {"class_id": 5, "count": 2, "name": "Mụn trứng cá"},
        {"class_id": 6, "count": 1, "name": "Nám"},
    ]
    Image.open(io.BytesIO(base64.b64decode(body["annotated_image"]))).verify()


@pytest.mark.parametrize(
    "payload",
    [None, {}, {"image": 123}, {"image": "không phải base64!"}, {"image": "bm90IGFuIGltYWdl"}],
)
def test_rejects_bad_input(client, payload):
    if payload is None:
        r = client.post("/analyze", data="x", content_type="application/json")
    else:
        r = client.post("/analyze", json=payload)
    assert r.status_code == 400
    assert r.get_json()["success"] is False


def test_rejects_oversized_upload(client):
    import api_server

    old = api_server.app.config["MAX_CONTENT_LENGTH"]
    api_server.app.config["MAX_CONTENT_LENGTH"] = 100
    try:
        r = client.post("/analyze", json={"image": "A" * 500})
    finally:
        api_server.app.config["MAX_CONTENT_LENGTH"] = old
    assert r.status_code == 413


def test_internal_error_is_not_leaked(client):
    _FakeYOLO.fail = True
    try:
        r = client.post("/analyze", json={"image": _jpeg_b64()})
    finally:
        _FakeYOLO.fail = False
    assert r.status_code == 500
    assert "bí mật" not in r.get_data(as_text=True)
