#!/usr/bin/env bash
# Cài hoặc cập nhật server Clever Skincare trên Ubuntu 22.04/24.04.
# Chạy lại nhiều lần được: bước nào đã xong thì bỏ qua.
#
#   sudo bash setup_server.sh
#
# Thường được gọi từ scripts/deploy_server.bat trên máy Windows; tệp này và
# 3 tệp mô hình được chép sẵn vào $UPLOAD_DIR.
# Không sửa Caddy: in ra đoạn cấu hình để thêm tay (xem docs/TRIEN_KHAI_A_Z.md bước 9).
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/nminduo2k5/skin-analyzer-api.git}"
BRANCH="${BRANCH:-main}"
PORT="${PORT:-5100}"
UPLOAD_DIR="${UPLOAD_DIR:-/tmp/clever-skincare-upload}"
BASE=/opt/clever-skincare
APP="$BASE/app"
SRV="$APP/server"
ENV_DIR=/etc/clever-skincare
ENV_FILE="$ENV_DIR/api.env"
SERVICE=clever-skincare-api
BACKUP_DIR=/var/backups/clever-skincare
# Tệp đi kèm (service, SHA256, đoạn Caddy): lấy cạnh script nếu được chép lên, không thì lấy trong repo.
HERE="$(cd "$(dirname "$0")" && pwd)"
deploy_file() { if [ -f "$HERE/$1" ]; then echo "$HERE/$1"; else echo "$SRV/deploy/$1"; fi; }

step() { printf '\n== %s\n' "$*"; }
die() { printf '\nLỖI: %s\n' "$*" >&2; exit 1; }
as_clever() { sudo -H -u clever "$@"; }

[ "$(id -u)" -eq 0 ] || die "cần chạy bằng sudo"
cd /tmp

step "1/8 Kiểm tra máy chủ"
echo "CPU: $(nproc)"
free -h | sed -n 1,2p
df -h / | tail -1
if ss -ltn "( sport = :$PORT )" | grep -q LISTEN && ! systemctl is-active --quiet "$SERVICE"; then
  die "cổng $PORT đã có chương trình khác dùng; chạy lại với PORT=5101 (và sửa Caddy tương ứng)"
fi
avail_mb=$(free -m | awk '/^Mem:/ {print $7}')
[ "$avail_mb" -ge 2500 ] || echo "CẢNH BÁO: chỉ còn ${avail_mb} MB RAM rảnh; 4 mô hình cần ~1,8 GB. Xem mục 'Chạy ít mô hình hơn'."

step "2/8 Gói hệ thống"
apt-get update -q
DEBIAN_FRONTEND=noninteractive apt-get install -y -q \
  git curl openssl python3-venv python3-pip postgresql libgl1 libglib2.0-0

step "3/8 Tài khoản chạy dịch vụ và mã nguồn ($BRANCH)"
id clever >/dev/null 2>&1 || useradd --system --create-home --home-dir "$BASE" --shell /usr/sbin/nologin clever
if [ -d "$APP/.git" ]; then
  as_clever git -C "$APP" fetch -q origin
  as_clever git -C "$APP" checkout -q "$BRANCH"
  as_clever git -C "$APP" pull -q --ff-only origin "$BRANCH"
else
  as_clever git clone -q -b "$BRANCH" "$REPO_URL" "$APP"
fi
git -C "$APP" log -1 --format='Mã nguồn: %h %s (%cd)' --date=short
[ -f "$SRV/accounts.py" ] || die "nhánh $BRANCH chưa có accounts.py: merge PR tài khoản vào main, hoặc chạy với BRANCH=feat/accounts-ensemble"

step "4/8 Thư viện Python (lần đầu mất 5-15 phút)"
[ -x "$SRV/.venv/bin/python" ] || as_clever python3 -m venv "$SRV/.venv"
as_clever "$SRV/.venv/bin/pip" install -q --upgrade pip
# PyTorch bản CPU, tránh tải bản CUDA nặng vài GB.
as_clever "$SRV/.venv/bin/python" -c "import torch, torchvision" 2>/dev/null ||
  as_clever "$SRV/.venv/bin/pip" install -q torch torchvision --index-url https://download.pytorch.org/whl/cpu
as_clever "$SRV/.venv/bin/pip" install -q -r "$SRV/requirements.txt"

step "5/8 Mô hình"
M="$SRV/models"
as_clever mkdir -p "$M"
if [ ! -f "$M/best.pt" ] || ! (cd "$M" && sha256sum -c --status best.pt.sha256 2>/dev/null); then
  for f in best.pt best.pt.sha256; do
    as_clever curl -fsSL -o "$M/$f" "https://github.com/nminduo2k5/skin-analyzer-api/releases/download/model-v2/$f"
  done
fi
for f in best_p2.pt yolo11x.pt rtdetr_l.pt; do
  if [ -f "$UPLOAD_DIR/$f" ]; then
    install -o clever -g clever -m 644 "$UPLOAD_DIR/$f" "$M/$f"
  fi
  [ -f "$M/$f" ] || die "thiếu $M/$f: chép từ máy Windows (scripts/deploy_server.bat)"
done
(cd "$M" && sha256sum -c best.pt.sha256 && sha256sum -c "$(deploy_file models.sha256)") ||
  die "tệp mô hình bị hỏng khi chép, chép lại"

step "6/8 PostgreSQL"
systemctl enable -q --now postgresql
mkdir -p "$ENV_DIR"
chmod 700 "$ENV_DIR"
if [ ! -f "$ENV_FILE" ]; then
  pass=$(openssl rand -hex 24)
  if sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='clever'" | grep -q 1; then
    sudo -u postgres psql -q <<<"ALTER USER clever WITH PASSWORD '$pass';"
  else
    sudo -u postgres psql -q <<<"CREATE USER clever WITH PASSWORD '$pass';"
  fi
  (umask 077 && printf 'DATABASE_URL=postgresql+psycopg://clever:%s@127.0.0.1:5432/clever_skincare\n' "$pass" >"$ENV_FILE")
  unset pass
  echo "Đã tạo $ENV_FILE (mật khẩu ngẫu nhiên, chỉ root đọc được)"
fi
sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='clever_skincare'" | grep -q 1 ||
  sudo -u postgres createdb -O clever clever_skincare
chmod 600 "$ENV_FILE"

step "7/8 Dịch vụ $SERVICE (cổng nội bộ $PORT)"
sed "s/127\.0\.0\.1:5100/127.0.0.1:$PORT/" "$(deploy_file "$SERVICE.service")" >"/etc/systemd/system/$SERVICE.service"
systemctl daemon-reload
systemctl enable -q "$SERVICE"
systemctl restart "$SERVICE"
echo "Đợi nạp mô hình (tối đa 3 phút)..."
health=""
for _ in $(seq 1 36); do
  if health=$(curl -fs "http://127.0.0.1:$PORT/health"); then break; fi
  sleep 5
done
[ -n "$health" ] || die "server không lên; xem log: journalctl -u $SERVICE -n 80"
python3 - "$health" <<'PY' || die "server chạy nhưng /health chưa đạt; xem log: journalctl -u clever-skincare-api -n 80"
import json, sys
d = json.loads(sys.argv[1])
files = [m["file"] for m in d.get("models", [])]
print("Mô hình:", ", ".join(files))
print("Đủ 8 lớp:", d.get("classes_match"), "| Cơ sở dữ liệu:", d.get("database"))
sys.exit(0 if d.get("status") == "ok" and d.get("classes_match") and d.get("database") == "ok" else 1)
PY

step "8/8 Sao lưu cơ sở dữ liệu hằng ngày (giữ 30 ngày)"
mkdir -p "$BACKUP_DIR"
chown postgres:postgres "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
cat >/etc/cron.d/clever-skincare-backup <<EOF
15 2 * * * postgres pg_dump -Fc clever_skincare > $BACKUP_DIR/clever_\$(date +\%F).dump && find $BACKUP_DIR -name 'clever_*.dump' -mtime +30 -delete
EOF
chmod 644 /etc/cron.d/clever-skincare-backup
echo "Lịch sao lưu: 02:15 mỗi ngày vào $BACKUP_DIR"

printf '\n== Caddy\n'
if grep -qs "reverse_proxy 127.0.0.1:$PORT" /etc/caddy/Caddyfile; then
  echo "Caddy đã chuyển API tới 127.0.0.1:$PORT."
  echo "Kiểm tra từ ngoài: curl https://clever-skincare.iclever.vn/health"
else
  echo "CÒN MỘT VIỆC LÀM TAY: thêm đoạn sau vào khối clever-skincare.iclever.vn trong /etc/caddy/Caddyfile"
  echo "(sao lưu trước, giữ nguyên dòng root của landing; chi tiết: docs/TRIEN_KHAI_A_Z.md bước 9):"
  echo
  sed "s/127\.0\.0\.1:5100/127.0.0.1:$PORT/" "$(deploy_file Caddyfile.snippet)"
  echo
  echo "Rồi: sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile && sudo systemctl reload caddy"
fi
rm -rf "$UPLOAD_DIR"
printf '\nXONG.\n'
