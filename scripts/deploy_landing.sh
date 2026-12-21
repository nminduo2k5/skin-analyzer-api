#!/usr/bin/env bash
# Đưa landing lên clever-skincare.iclever.vn.
# Caddy trên máy chủ phục vụ landing thẳng từ /home/duongnm/landing trong devbox (container cổng 2216),
# nên chỉ cần chép tệp vào đó; không cần sudo, không cần khởi động lại gì.
#
# Chạy từ Git Bash (cần Tailscale đang bật, tài khoản congty):
#   bash scripts/deploy_landing.sh
#
# Script: tạo lại build/landing -> sao lưu ~/landing -> chép đè -> kiểm tra trang thật.
set -euo pipefail
cd "$(dirname "$0")/.."

SSH_TARGET="${SSH_TARGET:-duongnm@100.92.227.67}"
SSH_PORT="${SSH_PORT:-2216}"
WEB_DIR="${WEB_DIR:-landing}"            # tính từ home của user: /home/duongnm/landing
SITE="${SITE:-https://clever-skincare.iclever.vn}"
FILES="index.html privacy.html xoa-tai-khoan.html styles.css favicon.png apple-touch-icon.png app-icon.png gioi-thieu.mp4 gioi-thieu-poster.jpg lora-medium.ttf lora-semibold.ttf OFL-Lora.txt"
STAMP="$(date +%Y%m%d-%H%M%S)"

echo "== 1/4 Tạo build/landing"
sh scripts/build_landing.sh >/dev/null
( cd build/landing && ls $FILES >/dev/null )
# Đổi số phiên bản CSS mỗi lần đưa lên để trình duyệt không dùng styles.css cũ trong bộ nhớ đệm.
sed -i "s/styles\.css?v=[A-Za-z0-9_-]*/styles.css?v=$STAMP/; s/href=\"styles\.css\"/href=\"styles.css?v=$STAMP\"/" build/landing/*.html

echo "== 2/4 Sao lưu ~/$WEB_DIR trên server"
ssh -p "$SSH_PORT" "$SSH_TARGET" "mkdir -p ~/$WEB_DIR ~/landing-backups && \
  tar -czf ~/landing-backups/landing-$STAMP.tgz -C ~ '$WEB_DIR' && \
  ls -1t ~/landing-backups/landing-*.tgz | tail -n +11 | xargs -r rm -f"

echo "== 3/4 Chép bản mới"
( cd build/landing && scp -q -P "$SSH_PORT" $FILES "$SSH_TARGET:$WEB_DIR/" )
ssh -p "$SSH_PORT" "$SSH_TARGET" "chmod 755 ~/$WEB_DIR && chmod 644 ~/$WEB_DIR/*"

echo "== 4/4 Kiểm tra $SITE"
ok=1
links=$(curl -fsS "$SITE/?v=$STAMP" | grep -c -E "drive.google|facebook.com|tiktok.com" || true)
echo "  Số dòng có link Drive/Facebook/TikTok: $links"
[ "$links" -ge 3 ] || ok=0
for f in $FILES; do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$SITE/$f?v=$STAMP")
  echo "  $f -> $code"
  [ "$code" = 200 ] || ok=0
done

if [ "$ok" = 1 ]; then
  echo "XONG: landing mới đã lên. Mở $SITE và nhấn Ctrl+F5."
else
  echo "CHƯA ĐẠT. Quay lại bản trước:"
  echo "  ssh -p $SSH_PORT $SSH_TARGET \"rm -rf ~/$WEB_DIR && tar -xzf ~/landing-backups/landing-$STAMP.tgz -C ~\""
  exit 1
fi
