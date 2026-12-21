#!/usr/bin/env sh
# Gom các tệp được phép công khai của landing vào build/landing.
# Chỉ chép danh sách dưới đây: ảnh, video, bản nháp khác trong landing/ không bao giờ bị đưa lên mạng.
# Sau đó chép build/landing lên máy chủ web (Caddy) đang phục vụ clever-skincare.iclever.vn.
set -eu
cd "$(dirname "$0")/.."
FILES="index.html privacy.html xoa-tai-khoan.html styles.css favicon.png apple-touch-icon.png app-icon.png gioi-thieu.mp4 gioi-thieu-poster.jpg lora-medium.ttf lora-semibold.ttf OFL-Lora.txt"
rm -rf build/landing
mkdir -p build/landing
for f in $FILES; do
  cp "landing/$f" "build/landing/$f"
done
echo "Đã tạo build/landing:"
ls build/landing
