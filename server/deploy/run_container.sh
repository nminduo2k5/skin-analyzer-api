#!/usr/bin/env bash
# Chạy server Clever Skincare trong container không có systemd
# (máy chủ công ty: ssh -p 2216 duongnm@100.92.227.67, xem docs/TRIEN_KHAI_A_Z.md).
#
#   bash run_container.sh start [BIND]   mặc định BIND=0.0.0.0:5000 (Caddy trên máy chủ gọi vào cổng này)
#   bash run_container.sh stop
#   bash run_container.sh status
#   bash run_container.sh backup         sao lưu cơ sở dữ liệu, giữ 30 ngày
#
# Container khởi động lại thì tiến trình mất: chạy lại "start".
set -euo pipefail

SRV="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$HOME/.config/clever-skincare/api.env}"
PID_FILE="$SRV/gunicorn.pid"
LOG_FILE="$SRV/server.log"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backups/clever-skincare}"

running() { [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; }

case "${1:-status}" in
start)
  bind="${2:-0.0.0.0:5000}"
  running && { echo "Đang chạy (pid $(cat "$PID_FILE"))"; exit 0; }
  sudo service postgresql start >/dev/null
  [ -f "$ENV_FILE" ] || { echo "Thiếu $ENV_FILE (DATABASE_URL)"; exit 1; }
  set -a
  # shellcheck disable=SC1090
  . "$ENV_FILE"
  set +a
  export YOLO_CONFIG_DIR="${YOLO_CONFIG_DIR:-$HOME/.config/Ultralytics}"
  cd "$SRV"
  nohup .venv/bin/gunicorn -w 1 --threads 2 --timeout 120 -b "$bind" \
    --pid "$PID_FILE" api_server:app >>"$LOG_FILE" 2>&1 </dev/null &
  port="${bind##*:}"
  echo "Đang nạp mô hình..."
  for _ in $(seq 1 36); do
    if out=$(curl -fs "http://127.0.0.1:$port/health"); then echo "$out"; exit 0; fi
    sleep 5
  done
  echo "Không lên được, xem $LOG_FILE"; exit 1
  ;;
stop)
  if running; then kill "$(cat "$PID_FILE")"; echo "Đã dừng"; else echo "Không chạy"; fi
  ;;
status)
  if running; then echo "Đang chạy (pid $(cat "$PID_FILE"))"; else echo "Không chạy"; fi
  ;;
backup)
  mkdir -p "$BACKUP_DIR" && chmod 700 "$BACKUP_DIR"
  f="$BACKUP_DIR/clever_$(date +%F).dump"
  sudo -u postgres pg_dump -Fc clever_skincare | tee "$f" >/dev/null
  find "$BACKUP_DIR" -name 'clever_*.dump' -mtime +30 -delete
  echo "Đã sao lưu: $f"
  ;;
*)
  echo "Dùng: $0 start [BIND] | stop | status | backup"; exit 1
  ;;
esac
