#!/usr/bin/env bash
# Build app iPhone (IPA chưa ký) trên Build Hub công ty rồi tải về máy.
#
#   bash /k/DACS/skin-ai/scripts/build_ios.sh
#
# Cần: biến môi trường Windows MACOS_BUILDER_TOKEN (xem docs/TRIEN_KHAI_A_Z.md,
# Phần 8) và bộ kit ở K:\DACS\macos-team-builder-kit.
# Tuỳ chọn: LICENSE_PUBLIC_KEY=<public key app trên CMS> để bật bản quyền (Phần 9).
# Kết quả: K:\DACS\skin-ai\mobile\build\ios-ipa\clever-skincare-<phiên bản>-unsigned.ipa
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MOBILE="$ROOT/mobile"
VERSION="$(grep '^version:' "$MOBILE/pubspec.yaml" | awk '{print $2}' | cut -d+ -f1)"
IPA="clever-skincare-$VERSION-unsigned.ipa"
API_BASE_URL="${API_BASE_URL:-https://clever-skincare.iclever.vn}"
LICENSE_PUBLIC_KEY="${LICENSE_PUBLIC_KEY:-}"
DEFINES="--dart-define=API_BASE_URL=$API_BASE_URL"
[ -n "$LICENSE_PUBLIC_KEY" ] && DEFINES="$DEFINES --dart-define=LICENSE_PUBLIC_KEY=$LICENSE_PUBLIC_KEY"

if [ -z "${MACOS_BUILDER_TOKEN:-}" ]; then
  MACOS_BUILDER_TOKEN="$(powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('MACOS_BUILDER_TOKEN','User')" | tr -d '\r')"
fi
if [ -z "$MACOS_BUILDER_TOKEN" ]; then
  echo "Chưa có MACOS_BUILDER_TOKEN. Xem docs/TRIEN_KHAI_A_Z.md, mục 8.2." >&2
  exit 1
fi
export MACOS_BUILDER_TOKEN PYTHONIOENCODING=utf-8

winpath() { if command -v cygpath >/dev/null; then cygpath -m "$1"; else echo "$1"; fi; }
hub() { python "$(winpath "$ROOT/scripts/build_hub.py")" "$@"; }

echo "== 1. Gom mã cần cho iOS (thư mục mobile/ đủ 300+ MB, quá giới hạn upload)"
STAGE="$MOBILE/build/ios-src"
rm -rf "$STAGE"
mkdir -p "$STAGE"
(cd "$MOBILE" && cp -r lib assets ios pubspec.yaml pubspec.lock l10n.yaml analysis_options.yaml "$STAGE/")
rm -rf "$STAGE/ios/Pods" "$STAGE/ios/.symlinks" "$STAGE/ios/Flutter/ephemeral"

echo "== 2. Giữ chỗ máy build (slot xcode)"
hub acquire_slot '{"task_type":"xcode","note":"Clever Skincare iOS build","wait":true,"max_wait_seconds":900}'
trap 'echo "== Nhả chỗ máy build"; hub release_slot || true' EXIT

echo "== 3. Upload mã lên /Users/duongnm/Work/clever-skincare"
hub upload_project "{\"local_dir\":\"$(winpath "$STAGE")\",\"project_name\":\"clever-skincare\",\"clean\":true}"

echo "== 4. Build trên máy Mac (khoảng 5-8 phút)"
read -r -d '' REMOTE <<EOF || true
set -e
export DEVELOPER_DIR=/Applications/Xcode-16.4.0.app/Contents/Developer
export PATH=\$HOME/Envs/flutter/bin:\$PATH
if [ ! -x \$HOME/Envs/flutter/bin/flutter ]; then
  mkdir -p \$HOME/Envs && cd \$HOME/Envs
  curl -sSfL -o flutter.zip https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_3.38.5-stable.zip
  unzip -q flutter.zip && rm flutter.zip
  flutter config --no-analytics >/dev/null 2>&1 || true
fi
flutter config --enable-swift-package-manager >/dev/null
xcrun simctl runtime match set iphoneos18.5 22G86 >/dev/null 2>&1 || true
cd \$HOME/Work/clever-skincare
flutter build ios --release --no-codesign $DEFINES 2>&1 | grep -v 'available)' | tail -15
cd build/ios && rm -rf Payload && mkdir Payload && cp -R iphoneos/Runner.app Payload/
mkdir -p \$HOME/Artifacts && rm -f \$HOME/Artifacts/$IPA
zip -qry \$HOME/Artifacts/$IPA Payload
ls -la \$HOME/Artifacts/$IPA
EOF
OUT="$(hub run_shell "$(python -c 'import json,sys; print(json.dumps({"script": sys.stdin.read(), "timeout": 1800}))' <<<"$REMOTE")")"
echo "$OUT"
echo "$OUT" | grep -q 'exit_code: 0' || { echo "Build lỗi, xem log ở trên." >&2; exit 1; }

echo "== 5. Tải IPA về máy (mạng chập chờn thì tự thử lại, tối đa 3 lần)"
OUTDIR="$MOBILE/build/ios-ipa"
TMPDIR_DL="$MOBILE/build/ios-ipa-tmp"
mkdir -p "$OUTDIR"
ok=0
for i in 1 2 3; do
  rm -rf "$TMPDIR_DL"
  mkdir -p "$TMPDIR_DL"
  if hub download_artifact "{\"artifact_rel_path\":\"$IPA\",\"local_dest\":\"$(winpath "$TMPDIR_DL")\"}" \
    && python -c "import sys,zipfile; sys.exit(zipfile.ZipFile(sys.argv[1]).testzip() is not None)" "$(winpath "$TMPDIR_DL/$IPA")"; then
    mv -f "$TMPDIR_DL/$IPA" "$OUTDIR/$IPA"
    ok=1
    break
  fi
  echo "Lần tải $i lỗi, thử lại..." >&2
done
rm -rf "$TMPDIR_DL"
[ "$ok" = 1 ] || { echo "Tải IPA lỗi 3 lần. File vẫn ở /Users/duongnm/Artifacts/$IPA trên máy Mac, chạy lại mục 8.5 để tải." >&2; exit 1; }

echo "XONG: $(winpath "$OUTDIR/$IPA")"
