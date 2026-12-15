#!/usr/bin/env bash
# Tải trọng số mô hình từ GitHub Release về server/models/.
# Cần GitHub CLI đã đăng nhập (`gh auth login`) với quyền đọc repo private.
#   ./scripts/download_model.sh            # bản mặc định
#   ./scripts/download_model.sh model-v2   # chọn bản khác
set -euo pipefail

TAG="${1:-model-v1}"
REPO="${MODEL_REPO:-nminduo2k5/skin-analyzer-api}"
DEST="$(cd "$(dirname "$0")/.." && pwd)/models"

mkdir -p "$DEST"
gh release download "$TAG" --repo "$REPO" --pattern 'best.pt' --pattern 'best.pt.sha256' --dir "$DEST" --clobber
(cd "$DEST" && sha256sum -c best.pt.sha256)
echo "Đã tải mô hình $TAG vào $DEST/best.pt"
