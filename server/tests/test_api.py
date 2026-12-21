"""Kiểm tra hợp đồng API mà ứng dụng di động dựa vào.

Mô hình YOLO và OpenCV được thay bằng bản giả để chạy nhanh, không cần torch
hay tệp trọng số.
"""

import base64
import io
import os
import sys
import types

import pytest
from PIL import Image


class _FakeBox:
    def __init__(self, cls, conf, xyxy):
        self.cls = [cls]
        self.conf = [conf]
        self.xyxy = [list(xyxy)]


class _FakeResult:
    def __init__(self, boxes):
        self.boxes = [_FakeBox(*b) for b in boxes]


APP_CLASSES = ["da_sam", "doi_moi", "lao_hoa", "lo_chan_long_to", "mao_mach", "mun_trung_ca", "nam", "tan_nhang"]
ALL8 = dict(enumerate(APP_CLASSES))

# Các vùng trên ảnh 32x24. A và D là hai nốt mụn khác nhau.
A, B, C, D, E, F = (1, 1, 8, 8), (10, 10, 20, 20), (0, 0, 4, 4), (22, 2, 30, 10), (2, 14, 8, 22), (24, 14, 31, 22)

# Bốn mô hình giả giống cấu hình mặc định của MODEL_PATH.
FAKE_MODELS = {
    "best.pt": {"names": ALL8, "boxes": [(5, 0.8, A), (6, 0.7, B), (99, 0.9, C)]},  # 99: không có tên -> bỏ
    # Mô hình 2 lớp: chỉ số 0 là đồi mồi (KHÔNG phải da sạm của app), 1 là mụn.
    "best_p2.pt": {
        "names": {0: "doi_moi", 1: "mun_trung_ca"},
        "boxes": [(1, 0.9, A), (1, 0.5, D), (0, 0.4, E)],  # mụn ở A trùng best.pt -> gộp
    },
    "yolo11x.pt": {"names": ALL8, "boxes": [(6, 0.6, B)]},  # nám trùng best.pt -> gộp
    "rtdetr_l.pt": {"names": ALL8, "boxes": [(7, 0.3, F)], "rtdetr": True},  # tàn nhang chỉ RT-DETR thấy
}


class RTDETRDetectionModel:
    pass


class _FakeYOLO:
    fail = False
    last_kwargs = {}

    def __init__(self, path):
        self.key = path.replace("\\", "/").split("/")[-1]
        self.names = FAKE_MODELS[self.key]["names"]
        self.model = RTDETRDetectionModel() if FAKE_MODELS[self.key].get("rtdetr") else object()
        self.kind = "yolo"

    def predict(self, **kwargs):
        _FakeYOLO.last_kwargs = kwargs
        if _FakeYOLO.fail:
            raise RuntimeError("bí mật nội bộ")
        return [_FakeResult(FAKE_MODELS[self.key]["boxes"])]


class _FakeRTDETR(_FakeYOLO):
    def __init__(self, path):
        super().__init__(path)
        self.kind = "rtdetr"


@pytest.fixture(scope="module")
def client():
    sys.modules["ultralytics"] = types.SimpleNamespace(YOLO=_FakeYOLO, RTDETR=_FakeRTDETR)
    # Tệp trọng số không có trong CI: coi như tồn tại khi nạp mô hình giả.
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(os.path, "isfile", lambda p: True)
        mp.setenv("DATABASE_URL", "sqlite://")
        import api_server

    api_server.app.config["TESTING"] = True
    with api_server.app.test_client() as c:
        yield c


def test_missing_model_file_gives_clear_error(client):
    import api_server

    with pytest.raises(FileNotFoundError, match="MODEL_PATH"):
        api_server._load_models(["models/khong_ton_tai.pt"])


def _jpeg_b64():
    buf = io.BytesIO()
    Image.new("RGB", (32, 24), (200, 150, 120)).save(buf, format="JPEG")
    return base64.b64encode(buf.getvalue()).decode()


def test_health(client):
    r = client.get("/health")
    assert r.status_code == 200
    body = r.get_json()
    assert body["status"] == "ok"
    assert [m["file"] for m in body["models"]] == ["best.pt", "best_p2.pt", "yolo11x.pt", "rtdetr_l.pt"]
    assert body["models"][1]["classes"] == ["doi_moi", "mun_trung_ca"]
    assert body["classes_match"] is True
    assert body["conf_threshold"] == pytest.approx(0.10)
    assert body["image_size"] == 640
    assert body["database"] == "ok"
    assert body["license"]["required"] is False


def test_predict_uses_configured_threshold(client):
    r = client.post("/analyze", json={"image": _jpeg_b64()})
    assert r.status_code == 200
    assert _FakeYOLO.last_kwargs["conf"] == pytest.approx(0.10)
    assert _FakeYOLO.last_kwargs["imgsz"] == 640


def test_exif_rotation_is_applied(client):
    # Ảnh lưu 40x20 nhưng cờ EXIF Orientation=6 (xoay 90°): mô hình phải nhận ảnh 20x40.
    buf = io.BytesIO()
    exif = Image.Exif()
    exif[0x0112] = 6
    Image.new("RGB", (40, 20), (200, 150, 120)).save(buf, format="JPEG", exif=exif)
    r = client.post("/analyze", json={"image": base64.b64encode(buf.getvalue()).decode()})
    assert r.status_code == 200
    assert _FakeYOLO.last_kwargs["source"].size == (20, 40)


def test_analyze_response_shape(client):
    _FakeYOLO.fail = False
    r = client.post("/analyze", json={"image": _jpeg_b64()})
    assert r.status_code == 200
    body = r.get_json()
    assert body["success"] is True
    # Mụn: A (best.pt + best_p2 gộp làm một) và D; đồi mồi E; nám B (best.pt + yolo11x gộp);
    # tàn nhang F chỉ RT-DETR thấy.
    assert body["total_issues"] == 5
    # 4 loại, 5 vùng: 59 - 6*3 - 2*4 = 33
    assert body["score"] == 33
    assert body["results"] == [
        {"class_id": 1, "count": 1, "name": "Đồi mồi"},
        {"class_id": 5, "count": 2, "name": "Mụn trứng cá"},
        {"class_id": 6, "count": 1, "name": "Nám"},
        {"class_id": 7, "count": 1, "name": "Tàn nhang"},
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


@pytest.mark.parametrize(
    "counts, expected",
    [
        ({}, 100),  # không có vấn đề: điểm tối đa
        ({5: 1}, 59),  # chỉ một vùng là đã xuống mức "Trung bình"
        ({5: 3}, 55),
        ({5: 2, 6: 1}, 49),
        ({0: 5, 2: 5, 5: 10, 6: 5}, 10),  # nhiều vấn đề: chạm sàn
    ],
)
def test_skin_score(client, counts, expected):
    import api_server

    assert api_server.skin_score(counts) == expected


def test_any_issue_scores_below_clean_skin(client):
    import api_server

    assert max(api_server.skin_score({c: 1}) for c in range(8)) < 60


def test_rtdetr_weights_use_rtdetr_loader(client):
    import api_server

    kinds = {p.split("/")[-1]: m.kind for p, m, _ in api_server.MODELS}
    assert kinds == {"best.pt": "yolo", "best_p2.pt": "yolo", "yolo11x.pt": "yolo", "rtdetr_l.pt": "rtdetr"}


def test_merge_keeps_best_box_per_region_and_class(client):
    import api_server

    merged = api_server.merge_detections(
        [
            (5, 0.4, (0, 0, 10, 10)),
            (5, 0.9, (1, 1, 10, 10)),  # cùng loại, chồng gần hết -> giữ cái 0.9
            (6, 0.3, (0, 0, 10, 10)),  # khác loại -> giữ
            (5, 0.2, (50, 50, 60, 60)),  # cùng loại nhưng chỗ khác -> giữ
            (5, 0.1, (52, 52, 55, 55)),  # nốt nhỏ nằm trọn trong khung trên -> gộp
            (5, 0.15, (58, 40, 70, 52)),  # chạm nhẹ khung trên -> vẫn là vùng riêng
        ]
    )
    assert sorted((c, s) for c, s, _ in merged) == [(5, 0.15), (5, 0.2), (5, 0.9), (6, 0.3)]
