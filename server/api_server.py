"""Máy chủ phân tích da cho ứng dụng Clever Skincare.

Chạy thử trên máy:   python api_server.py
Chạy bản phát hành:  gunicorn -w 1 --threads 2 --timeout 120 -b 0.0.0.0:$PORT api_server:app

Biến môi trường:
  MODEL_PATH        một hoặc nhiều tệp trọng số (YOLO hoặc RT-DETR), cách nhau bởi dấu
                    phẩy. Mặc định dùng cả 4 mô hình đã huấn luyện:
                    models/best.pt (YOLO26x), models/best_p2.pt (YOLO26x-P2, mụn + đồi mồi),
                    models/yolo11x.pt, models/rtdetr_l.pt.
                    Mọi mô hình cùng chạy; lớp được nhận theo TÊN. Các khung cùng loại
                    trùng nhau được gộp, giữ khung tin cậy nhất.
  MERGE_IOU         hai khung cùng loại có IoU >= giá trị này là một vùng (mặc định 0.5)
  MERGE_CONTAIN     khung cùng loại nằm trong khung khác >= tỉ lệ diện tích này cũng là
                    một vùng, tránh đếm cả cụm lẫn từng nốt (mặc định 0.7)
  MAX_UPLOAD_MB     dung lượng tối đa một yêu cầu, tính bằng MB (mặc định 10)
  CONF_THRESHOLD    ngưỡng tin cậy tối thiểu của một vùng phát hiện, 0–1 (mặc định 0.10,
                    chọn theo đường cong precision/recall lúc huấn luyện).
                    Thấp hơn: bắt được nhiều vùng hơn nhưng dễ báo nhầm hơn.
  IMAGE_SIZE        cạnh ảnh đưa vào mô hình, pixel (mặc định 640, đúng cỡ lúc huấn luyện)
  CORS_ORIGINS      danh sách origin cho phép, cách nhau bởi dấu phẩy. Để trống
                    thì tắt CORS (ứng dụng di động không cần CORS).
  DATABASE_URL      cơ sở dữ liệu tài khoản + lịch sử (PostgreSQL khi phát hành).
                    Xem accounts.py.
  LICENSE_REQUIRED, LICENSE_PRODUCT_ID, LICENSE_PUBLIC_KEY
                    kiểm license iClever trước khi phân tích (mặc định tắt).
                    Xem license_gate.py.
"""

import base64
import binascii
import io
import logging
import os

from flask import Flask, jsonify, request
from PIL import Image, ImageDraw, ImageFont, ImageOps, UnidentifiedImageError
import ultralytics

import accounts
import license_gate
from ultralytics import YOLO

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("skin-api")

MODEL_PATHS = [
    p.strip()
    for p in os.environ.get(
        "MODEL_PATH", "models/best.pt,models/best_p2.pt,models/yolo11x.pt,models/rtdetr_l.pt"
    ).split(",")
    if p.strip()
]
MERGE_IOU = float(os.environ.get("MERGE_IOU", "0.5"))
MERGE_CONTAIN = float(os.environ.get("MERGE_CONTAIN", "0.7"))
MAX_UPLOAD_MB = float(os.environ.get("MAX_UPLOAD_MB", "10"))
CONF_THRESHOLD = float(os.environ.get("CONF_THRESHOLD", "0.10"))
IMAGE_SIZE = int(os.environ.get("IMAGE_SIZE", "640"))
# Ảnh lớn hơn cạnh này được thu nhỏ trước khi chạy mô hình (mô hình chạy ở 640px).
MAX_IMAGE_SIDE = 2048

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = int(MAX_UPLOAD_MB * 1024 * 1024)
# Chặn "bom giải nén" ảnh có kích thước khai báo khổng lồ.
Image.MAX_IMAGE_PIXELS = 40_000_000

_cors_origins = [o.strip() for o in os.environ.get("CORS_ORIGINS", "").split(",") if o.strip()]
if _cors_origins:
    from flask_cors import CORS

    CORS(app, origins=_cors_origins)

# Tài khoản và lịch sử (không lưu ảnh). Lỗi cơ sở dữ liệu không ảnh hưởng /analyze.
accounts.init_app(app, os.environ.get("DATABASE_URL"))

# Thứ tự phải khớp với lib/models/skin_condition.dart trong ứng dụng.
CLASSES = ["da_sam", "doi_moi", "lao_hoa", "lo_chan_long_to", "mao_mach", "mun_trung_ca", "nam", "tan_nhang"]
CLASS_NAMES = ["Da sạm", "Đồi mồi", "Lão hóa", "Lỗ chân lông to", "Mao mạch", "Mụn trứng cá", "Nám", "Tàn nhang"]
# Nhãn vẽ trên ảnh (không dấu để font mặc định nào cũng hiển thị được).
CLASS_LABELS = ["Da sam", "Doi moi", "Lao hoa", "Lo chan long to", "Mao mach", "Mun trung ca", "Nam", "Tan nhang"]
# Cùng màu với ứng dụng (skin_condition.dart) để ảnh khớp với danh sách kết quả.
CLASS_COLORS = ["#92400E", "#059669", "#7C3AED", "#2563EB", "#DB2777", "#DC2626", "#0E7490", "#EA580C"]


def _load_models(paths):
    """Nạp các mô hình.

    Trả về danh sách (path, model, {chỉ số lớp của mô hình: class_id của ứng dụng}).
    """
    loaded = []
    owned = set()
    for path in paths:
        if not os.path.isfile(path):
            raise FileNotFoundError(
                f"Không tìm thấy tệp mô hình '{os.path.abspath(path)}'. "
                "Đặt tệp vào server/models/ hoặc chỉnh biến MODEL_PATH."
            )
        m = YOLO(path)
        # Trọng số RT-DETR phải chạy bằng lớp RTDETR (hậu xử lý khác YOLO).
        if type(getattr(m, "model", None)).__name__ == "RTDETRDetectionModel":
            m = ultralytics.RTDETR(path)
        names = getattr(m, "names", None) or {}
        mapping = {}
        for idx, name in names.items():
            if name not in CLASSES:
                log.warning("Bỏ qua lớp lạ '%s' của mô hình %s", name, path)
                continue
            class_id = CLASSES.index(name)
            mapping[int(idx)] = class_id
            owned.add(class_id)
        log.info(
            "Đã tải mô hình %s, dùng các lớp: %s",
            os.path.abspath(path),
            [CLASSES[c] for c in sorted(mapping.values())],
        )
        loaded.append((path, m, mapping))
    missing = [c for i, c in enumerate(CLASSES) if i not in owned]
    if missing:
        log.warning("Không mô hình nào nhận diện các lớp: %s", missing)
    log.info("Ngưỡng conf=%s, imgsz=%s", CONF_THRESHOLD, IMAGE_SIZE)
    return loaded


MODELS = _load_models(MODEL_PATHS)


# Thang điểm: da không có vùng nào được phát hiện mới đạt 100. Chỉ cần có vấn đề
# là điểm tối đa còn SCORE_CAP_WITH_ISSUES (thuộc mức "Trung bình" trong app),
# rồi trừ thêm theo số loại và số vùng. Thấp nhất SCORE_FLOOR.
SCORE_CAP_WITH_ISSUES = 59
SCORE_PER_EXTRA_TYPE = 6
SCORE_PER_EXTRA_AREA = 2
SCORE_FLOOR = 10


def skin_score(detection_counts):
    """detection_counts: {class_id: số vùng}. Trả về điểm 0–100."""
    total = sum(detection_counts.values())
    if total == 0:
        return 100
    types = len(detection_counts)
    score = (
        SCORE_CAP_WITH_ISSUES
        - SCORE_PER_EXTRA_TYPE * (types - 1)
        - SCORE_PER_EXTRA_AREA * (total - 1)
    )
    return max(SCORE_FLOOR, score)


def _overlap(a, b):
    """Trả về (IoU, tỉ lệ diện tích khung nhỏ hơn nằm trong khung kia)."""
    ix = max(0.0, min(a[2], b[2]) - max(a[0], b[0]))
    iy = max(0.0, min(a[3], b[3]) - max(a[1], b[1]))
    inter = ix * iy
    area_a = (a[2] - a[0]) * (a[3] - a[1])
    area_b = (b[2] - b[0]) * (b[3] - b[1])
    union = area_a + area_b - inter
    smaller = min(area_a, area_b)
    return (inter / union if union > 0 else 0.0), (inter / smaller if smaller > 0 else 0.0)


def _same_region(a, b, iou, contain):
    i, c = _overlap(a, b)
    return i >= iou or c >= contain


def merge_detections(detections, iou=None, contain=None):
    """Gộp khung của nhiều mô hình: cùng loại và trùng vùng thì giữ khung tin cậy nhất."""
    iou = MERGE_IOU if iou is None else iou
    contain = MERGE_CONTAIN if contain is None else contain
    kept = []
    for det in sorted(detections, key=lambda d: -d[1]):
        if all(k[0] != det[0] or not _same_region(k[2], det[2], iou, contain) for k in kept):
            kept.append(det)
    return kept


def detect(image):
    """Chạy mọi mô hình, gộp kết quả; trả về danh sách (class_id, conf, (x1, y1, x2, y2))."""
    detections = []
    for _, m, mapping in MODELS:
        result = m.predict(source=image, conf=CONF_THRESHOLD, imgsz=IMAGE_SIZE, verbose=False)[0]
        for box in result.boxes:
            class_id = mapping.get(int(box.cls[0]))
            if class_id is None:
                continue
            x1, y1, x2, y2 = (float(v) for v in box.xyxy[0])
            detections.append((class_id, float(box.conf[0]), (x1, y1, x2, y2)))
    return merge_detections(detections)


def draw_detections(image, detections):
    """Vẽ khung và nhãn lên bản sao của ảnh."""
    canvas = image.copy()
    draw = ImageDraw.Draw(canvas)
    side = max(canvas.size)
    width = max(2, side // 400)
    try:
        font = ImageFont.load_default(size=max(12, side // 55))
    except TypeError:  # Pillow cũ không có tham số size
        font = ImageFont.load_default()
    # Vẽ khung có độ tin cậy thấp trước để khung chắc chắn nằm trên cùng.
    for class_id, conf, (x1, y1, x2, y2) in sorted(detections, key=lambda d: d[1]):
        color = CLASS_COLORS[class_id]
        draw.rectangle([x1, y1, x2, y2], outline=color, width=width)
        label = f"{CLASS_LABELS[class_id]} {conf:.2f}"
        left, top, right, bottom = draw.textbbox((0, 0), label, font=font)
        tw, th = right - left, bottom - top
        pad = max(2, width)
        ty = y1 - th - 2 * pad if y1 - th - 2 * pad >= 0 else y1
        draw.rectangle([x1, ty, x1 + tw + 2 * pad, ty + th + 2 * pad], fill=color)
        draw.text((x1 + pad - left, ty + pad - top), label, fill="#FFFFFF", font=font)
    return canvas


def _error(message, status):
    return jsonify({"success": False, "error": message}), status


@app.errorhandler(413)
def _too_large(_):
    return _error(f"Ảnh vượt quá {MAX_UPLOAD_MB:g}MB", 413)


@app.route("/analyze", methods=["POST"])
@license_gate.require_license
def analyze():
    data = request.get_json(silent=True)
    if not isinstance(data, dict) or not isinstance(data.get("image"), str):
        return _error("Thiếu trường 'image' (base64)", 400)

    try:
        image_data = base64.b64decode(data["image"], validate=True)
        image = Image.open(io.BytesIO(image_data))
        image.load()
        # Ảnh chụp điện thoại thường lưu nằm ngang kèm cờ xoay EXIF: xoay về đúng chiều.
        image = ImageOps.exif_transpose(image)
        image = image.convert("RGB")
    except (binascii.Error, ValueError, UnidentifiedImageError, OSError, Image.DecompressionBombError):
        return _error("Ảnh không hợp lệ", 400)

    image.thumbnail((MAX_IMAGE_SIDE, MAX_IMAGE_SIDE))

    try:
        detections = detect(image)

        detection_counts = {}
        for class_id, _, _ in detections:
            detection_counts[class_id] = detection_counts.get(class_id, 0) + 1

        results_vn = [
            {"name": CLASS_NAMES[class_id], "count": count, "class_id": class_id}
            for class_id, count in sorted(detection_counts.items())
        ]

        buffered = io.BytesIO()
        draw_detections(image, detections).save(buffered, format="JPEG", quality=85)
        annotated_base64 = base64.b64encode(buffered.getvalue()).decode()

        total_issues = sum(detection_counts.values())
        score = skin_score(detection_counts)
    except Exception:
        # Ghi chi tiết vào log máy chủ, không trả về cho client.
        log.exception("Phân tích thất bại")
        return _error("Lỗi máy chủ khi phân tích ảnh", 500)

    return jsonify(
        {
            "success": True,
            "score": score,
            "total_issues": total_issues,
            "results": results_vn,
            "annotated_image": annotated_base64,
        }
    )


@app.route("/health", methods=["GET"])
def health():
    covered = sorted({c for _, _, mapping in MODELS for c in mapping.values()})
    return jsonify(
        {
            "status": "ok",
            "models": [
                {"file": os.path.basename(path), "classes": [CLASSES[c] for c in sorted(mapping.values())]}
                for path, _, mapping in MODELS
            ],
            "classes_match": covered == list(range(len(CLASSES))),
            "conf_threshold": CONF_THRESHOLD,
            "image_size": IMAGE_SIZE,
            "database": accounts.status(),
            "license": license_gate.status(),
        }
    )


if __name__ == "__main__":
    # Chỉ dùng khi phát triển. Bản phát hành chạy bằng gunicorn (xem Procfile).
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=False)
