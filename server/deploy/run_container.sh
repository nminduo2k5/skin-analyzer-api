#!/usr/bin/env bash
# Chạy server Clever Skincare trong container không có systemd
# (máy chủ công ty: ssh -p 2216 duongnm@100.92.227.67, xem docs/TRIEN_KHAI_A_Z.md).
#
#   bash run_container.sh start [BIND]   mặc định BIND=0.0.0.0:5000 (Caddy trên máy chủ gọi vào cổng này)
#   bash run_container.sh stop                 chờ gunicorn thoát hẳn (tối đa 40 giây)
#   bash run_container.sh restart              stop rồi start (dùng khi cập nhật mã hoặc api.env)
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
# Dữ liệu PostgreSQL nằm trong home: devbox có thể bị dựng lại (mất mọi thứ ngoài home).
PGDATA_DIR="${PGDATA_DIR:-$HOME/pgdata}"
PGBIN=/usr/lib/postgresql/14/bin

# Devbox dựng lại thì mất các gói hệ thống: cài lại khi thiếu.
ensure_packages() {
  if [ ! -x "$PGBIN/pg_ctl" ] || ! ldconfig -p | grep -q libGL.so.1; then
    echo "Cài lại gói hệ thống (postgresql, libgl1)..."
    sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postgresql libgl1 libglib2.0-0 >/dev/null
    sudo service postgresql stop >/dev/null 2>&1 || true
  fi
}

start_db() {
  [ -f "$PGDATA_DIR/PG_VERSION" ] || { echo "Thiếu cơ sở dữ liệu $PGDATA_DIR (xem docs/TRIEN_KHAI_A_Z.md, Phần 6)"; exit 1; }
  "$PGBIN/pg_ctl" -D "$PGDATA_DIR" status >/dev/null 2>&1 ||
    "$PGBIN/pg_ctl" -D "$PGDATA_DIR" -l "$PGDATA_DIR/server.log" -w start >/dev/null
}

running() { [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; }

case "${1:-status}" in
start)
  bind="${2:-0.0.0.0:5000}"
  running && { echo "Đang chạy (pid $(cat "$PID_FILE"))"; exit 0; }
  ensure_packages
  start_db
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
  if running; then
    pid="$(cat "$PID_FILE")"
    kill "$pid"
    # gunicorn thoát dần (chờ request đang chạy xong), phải đợi nó thoát hẳn rồi mới start lại được
    for _ in $(seq 1 40); do kill -0 "$pid" 2>/dev/null || break; sleep 1; done
    if kill -0 "$pid" 2>/dev/null; then kill -9 "$pid"; sleep 1; echo "Đã dừng (buộc tắt sau 40 giây)"; else echo "Đã dừng"; fi
    rm -f "$PID_FILE"
  else echo "Không chạy"; fi
  ;;
restart)
  bash "$0" stop
  exec bash "$0" start "${2:-0.0.0.0:5000}"
  ;;
status)
  if running; then echo "Đang chạy (pid $(cat "$PID_FILE"))"; else echo "Không chạy"; fi
  ;;
backup)
  mkdir -p "$BACKUP_DIR" && chmod 700 "$BACKUP_DIR"
  f="$BACKUP_DIR/clever_$(date +%F).dump"
  start_db
  "$PGBIN/pg_dump" -h /tmp -Fc clever_skincare >"$f"
  find "$BACKUP_DIR" -name 'clever_*.dump' -mtime +30 -delete
  echo "Đã sao lưu: $f"
  ;;
*)
  echo "Dùng: $0 start [BIND] | stop | restart | status | backup"; exit 1
  ;;
esac
