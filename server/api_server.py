"""Máy chủ phân tích da cho ứng dụng Clever Skincare.

Chạy thử trên máy:   python api_server.py
Chạy bản phát hành:  gunicorn -w 1 --threads 2 --timeout 120 -b 0.0.0.0:$PORT api_server:app

Biến môi trường:
  MODEL_PATH        đường dẫn tới trọng số YOLO (mặc định models/best.pt, tải bằng scripts/download_model.sh)
  MAX_UPLOAD_MB     dung lượng tối đa một yêu cầu, tính bằng MB (mặc định 10)
  CORS_ORIGINS      danh sách origin cho phép, cách nhau bởi dấu phẩy. Để trống
                    thì tắt CORS (ứng dụng di động không cần CORS).
"""

import base64
import binascii
import io
import logging
import os

import cv2
from flask import Flask, jsonify, request
from PIL import Image, UnidentifiedImageError
from ultralytics import YOLO

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("skin-api")

MODEL_PATH = os.environ.get("MODEL_PATH", "models/best.pt")
MAX_UPLOAD_MB = float(os.environ.get("MAX_UPLOAD_MB", "10"))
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

model = YOLO(MODEL_PATH)
log.info("Đã tải mô hình từ %s", MODEL_PATH)

# Thứ tự phải khớp với lib/models/skin_condition.dart trong ứng dụng.
CLASSES = ["da_sam", "doi_moi", "lao_hoa", "lo_chan_long_to", "mao_mach", "mun_trung_ca", "nam", "tan_nhang"]
CLASS_NAMES = ["Da sạm", "Đồi mồi", "Lão hóa", "Lỗ chân lông to", "Mao mạch", "Mụn trứng cá", "Nám", "Tàn nhang"]


def _error(message, status):
    return jsonify({"success": False, "error": message}), status


@app.errorhandler(413)
def _too_large(_):
    return _error(f"Ảnh vượt quá {MAX_UPLOAD_MB:g}MB", 413)


@app.route("/analyze", methods=["POST"])
def analyze():
    data = request.get_json(silent=True)
    if not isinstance(data, dict) or not isinstance(data.get("image"), str):
        return _error("Thiếu trường 'image' (base64)", 400)

    try:
        image_data = base64.b64decode(data["image"], validate=True)
        image = Image.open(io.BytesIO(image_data))
        image.load()
        image = image.convert("RGB")
    except (binascii.Error, ValueError, UnidentifiedImageError, OSError, Image.DecompressionBombError):
        return _error("Ảnh không hợp lệ", 400)

    image.thumbnail((MAX_IMAGE_SIDE, MAX_IMAGE_SIDE))

    try:
        result = model.predict(source=image, conf=0.25, imgsz=640, verbose=False)[0]

        detection_counts = {}
        for box in result.boxes:
            class_id = int(box.cls[0])
            if 0 <= class_id < len(CLASSES):
                detection_counts[class_id] = detection_counts.get(class_id, 0) + 1

        results_vn = [
            {"name": CLASS_NAMES[class_id], "count": count, "class_id": class_id}
            for class_id, count in sorted(detection_counts.items())
        ]

        annotated = cv2.cvtColor(result.plot(), cv2.COLOR_BGR2RGB)
        buffered = io.BytesIO()
        Image.fromarray(annotated).save(buffered, format="JPEG", quality=85)
        annotated_base64 = base64.b64encode(buffered.getvalue()).decode()

        total_issues = sum(detection_counts.values())
        score = max(0, 100 - total_issues * 2)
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
    return jsonify({"status": "ok"})


if __name__ == "__main__":
    # Chỉ dùng khi phát triển. Bản phát hành chạy bằng gunicorn (xem Procfile).
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=False)
