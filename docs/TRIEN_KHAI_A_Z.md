# Triển khai Clever Skincare từ A đến Z

Tài liệu này ghi đúng cách server đang chạy thật (cập nhật 18/12/2026). Mọi lệnh chép-dán là chạy được, không có chỗ phải tự điền.

- Lệnh ghi **"Trên máy Windows"**: chạy trong **Git Bash** (cửa sổ có dấu nhắc `HP@DESKTOP-... MINGW64`).
- Lệnh ghi **"Trên server"**: chạy sau khi đã SSH vào (dấu nhắc dạng `duongnm@31dab52a7d96`; tên máy đổi mỗi lần devbox bị dựng lại).

## Thông tin máy chủ

| | Giá trị |
|---|---|
| Tên miền | `https://clever-skincare.iclever.vn` |
| Lệnh vào server | `ssh -p 2216 duongnm@100.92.227.67` |
| Mạng | Tailscale, tài khoản **congty**, tailnet `namto908.github` |
| Máy chủ vật lý | `servericlever2` (IP công khai `14.225.83.198`), chạy Caddy, do anh leader quản lý |
| Devbox (container) của mình | hostname `31dab52a7d96` (đổi mỗi lần devbox bị dựng lại: `42722a6cef17` → `78a1d447cfba` → `31dab52a7d96` ngày 18/12), Ubuntu 22.04, 20 CPU, 47 GB RAM, sudo không cần mật khẩu, **không có systemd, không có cron** |
| Mã nguồn server | `/home/duongnm/clever-skincare` (repo `nminduo2k5/skin-analyzer-api`) |
| Cổng server Python | `5000` |
| Tệp cấu hình bí mật | `/home/duongnm/.config/clever-skincare/api.env` (chỉ mình đọc được) |
| Cơ sở dữ liệu | PostgreSQL 14, dữ liệu ở `/home/duongnm/pgdata` (trong home, không mất khi devbox bị dựng lại), database `clever_skincare`, user `clever` |
| Thư mục landing | `/home/duongnm/landing` |
| Bản cũ (để quay lại khi cần) | `/home/duongnm/skin-analyzer-api` (đang tắt) |

## Mô hình chạy

```
Điện thoại / trình duyệt ──HTTPS──► Caddy trên servericlever2 (clever-skincare.iclever.vn)
    ├─ /health /analyze /auth/* /me /history ─► devbox cổng 5000: gunicorn (server Python, 4 mô hình)
    │                                              └─► PostgreSQL 127.0.0.1:5432 (tài khoản, lịch sử)
    └─ mọi đường dẫn khác ───────────────────► /home/duongnm/landing (HTML tĩnh)
```

- Caddy và HTTPS do anh leader quản lý. Mình **không** sửa được Caddy từ devbox.
- Devbox không có systemd: server chạy nền bằng `nohup` qua script [server/deploy/run_container.sh](../server/deploy/run_container.sh). Tắt cửa sổ SSH thì server vẫn chạy. **Devbox khởi động lại thì server tắt**, phải bật lại (Phần 2).

---

## Phần 1. Kết nối vào server (làm một lần)

### 1.1. Tailscale

1. Cài Tailscale cho Windows: https://tailscale.com/download/windows
2. Đăng nhập bằng tài khoản được anh leader mời vào tailnet `namto908.github`.
3. Nếu máy có nhiều tài khoản Tailscale, chọn đúng tài khoản công ty. Trên máy Windows:

```bash
"/c/Program Files/Tailscale/tailscale.exe" switch --list
"/c/Program Files/Tailscale/tailscale.exe" switch congty
"/c/Program Files/Tailscale/tailscale.exe" status | grep servericlever2
```

Dòng cuối phải in ra `100.92.227.67  servericlever2 ...`.

### 1.2. Khoá SSH

Trên máy Windows:

```bash
ls ~/.ssh/id_ed25519.pub || ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -C clever-skincare-deploy
cat ~/.ssh/id_ed25519.pub
```

- Gửi anh leader **chỉ dòng in ra** (bắt đầu bằng `ssh-ed25519`), nhờ thêm vào user `duongnm` của devbox.
- Tệp `~/.ssh/id_ed25519` (không có `.pub`) là khoá bí mật: không gửi ai, không đưa vào git.
- Máy hiện tại đã có khoá `clever-skincare-deploy` và đã được cấp quyền: bỏ qua bước này.

### 1.3. Thử vào

Trên máy Windows:

```bash
ssh -p 2216 duongnm@100.92.227.67
```

Thấy dấu nhắc `duongnm@31dab52a7d96:~$` (hoặc tên máy khác nếu devbox bị dựng lại) là vào được. Gõ `exit` để thoát.

Lỗi hay gặp:

| Thông báo | Cách xử lý |
|---|---|
| `Connection timed out` | Tailscale chưa bật hoặc đang ở tài khoản cá nhân: làm lại 1.1 |
| `Permission denied (publickey)` | Khoá chưa được thêm, hoặc gõ nhầm cổng `22` (đó là máy chủ vật lý, không phải devbox): dùng đúng `-p 2216` |
| `Bad port` | Gõ sai số cổng: phải là `-p 2216` |

---

## Phần 2. Bật, tắt, kiểm tra server

Trên server:

```bash
bash ~/clever-skincare/server/deploy/run_container.sh status    # xem đang chạy hay không
bash ~/clever-skincare/server/deploy/run_container.sh start     # bật (đợi 30-60 giây nạp 4 mô hình)
bash ~/clever-skincare/server/deploy/run_container.sh stop      # tắt (chờ gunicorn thoát hẳn, tối đa 40 giây)
bash ~/clever-skincare/server/deploy/run_container.sh restart   # tắt rồi bật: dùng sau khi đổi mã hoặc api.env
tail -n 50 ~/clever-skincare/server/server.log                  # xem log
curl -s http://127.0.0.1:5000/health                            # kiểm tra trong devbox
```

`start` in ra JSON có `"status":"ok"`, đủ 4 mô hình, `"database":"ok"` là được. Sau đó gõ `exit`, server vẫn chạy.

Kiểm tra từ ngoài Internet, trên máy Windows:

```bash
curl -s https://clever-skincare.iclever.vn/health
```

| Kết quả | Ý nghĩa |
|---|---|
| JSON `"status":"ok"` | Bình thường |
| `502 Bad Gateway` | Server trong devbox chưa chạy hoặc đang nạp mô hình: vào server chạy `status`, `start` |
| Trang HTML của landing | Caddy chưa chuyển đường dẫn này vào cổng 5000: báo anh leader |

---

## Phần 3. Cập nhật server khi có mã mới

### 3.1. Lần đầu sau khi PR #8 merge vào `main`

Hiện devbox đang ở nhánh `feat/accounts-ensemble`, có 2 tệp chép tay (`server/accounts.py`, `server/requirements.txt`) và thư mục `server/deploy/` chưa có trong git. Sau khi bạn commit, push và PR #8 đã merge vào `main`, trên server chạy **đúng một lần**:

```bash
bash ~/clever-skincare/server/deploy/run_container.sh stop
cp ~/clever-skincare/server/deploy/run_container.sh ~/run_container.sh.bak
cd ~/clever-skincare
git checkout -- server/accounts.py server/requirements.txt
rm -rf server/deploy
git fetch origin
git checkout main
git pull --ff-only origin main
server/.venv/bin/pip install -r server/requirements.txt
bash ~/clever-skincare/server/deploy/run_container.sh start
```

Nếu `server/deploy/run_container.sh` chưa có trong `main` (lệnh cuối báo không thấy tệp): chạy `bash ~/run_container.sh.bak start` để bật lại server, rồi kiểm tra lại commit.

### 3.2. Các lần sau

Trên server:

```bash
cd ~/clever-skincare
git pull --ff-only origin main
server/.venv/bin/pip install -r server/requirements.txt
bash server/deploy/run_container.sh restart
```

- Dòng `pip install` chỉ cần khi `server/requirements.txt` đổi. Chạy thừa cũng không sao.
- `restart` = `stop` chờ gunicorn thoát hẳn rồi `start`. Nếu chạy `stop` và `start` rời nhau thì phải chờ `status` báo `Không chạy` rồi mới `start`, vì gunicorn thoát dần vài giây; `start` ngay sẽ báo "Đang chạy" và không bật gì cả (sự cố 21/12).
- Server tắt khoảng 1 phút trong lúc nạp lại mô hình: tránh cập nhật giờ cao điểm.
- Đổi thứ tự 8 lớp trong `server/api_server.py` thì app cũ trên điện thoại hiển thị sai: phải phát hành app mới cùng lúc.

### 3.3. Quay lại bản cũ khi bản mới lỗi

Trên server:

```bash
bash ~/clever-skincare/server/deploy/run_container.sh stop
cd ~/clever-skincare
git log --oneline -5                 # xem các commit gần nhất
git checkout HEAD~1                  # lùi 1 commit
bash server/deploy/run_container.sh start
```

Sửa xong thì `git checkout main` rồi làm lại 3.2.

---

## Phần 4. Cập nhật landing

Trên máy Windows, sửa tệp trong `K:\DACS\skin-ai\landing\` rồi chạy:

```bash
cd /k/DACS/skin-ai
bash scripts/deploy_landing.sh
```

Script [scripts/deploy_landing.sh](../scripts/deploy_landing.sh) tự làm:

1. Gom đúng 9 tệp được phép công khai vào `build/landing/` (`index.html`, `privacy.html`, `xoa-tai-khoan.html`, `styles.css`, `favicon.png`, `apple-touch-icon.png`, `app-icon.png`, `gioi-thieu.mp4`, `gioi-thieu-poster.jpg`). Ảnh đánh dấu, bản nháp, video gốc trong `landing/` **không** bao giờ được đưa lên.
2. Gắn số phiên bản mới vào `styles.css?v=...` để trình duyệt không dùng giao diện cũ.
3. Sao lưu `/home/duongnm/landing` vào `/home/duongnm/landing-backups/` (giữ 10 bản gần nhất).
4. Chép bản mới lên và kiểm tra trang thật.

Ra `XONG` là xong. Ra `CHƯA ĐẠT` thì script in sẵn lệnh quay lại bản trước.

Thêm tệp mới cho landing (ảnh, video): thêm tên tệp vào dòng `FILES=` ở **cả hai** tệp `scripts/build_landing.sh` và `scripts/deploy_landing.sh`.

---

## Phần 5. Sao lưu cơ sở dữ liệu

Devbox không có cron, nên chưa tự sao lưu được. Làm tay, ít nhất mỗi tuần một lần. Trên server:

```bash
bash ~/clever-skincare/server/deploy/run_container.sh backup
ls -lh ~/backups/clever-skincare/
```

Bản sao lưu giữ 30 ngày, khớp cam kết ở trang `xoa-tai-khoan.html`. Chép một bản về máy Windows cho an toàn, trên máy Windows:

```bash
mkdir -p /d/backups/clever-skincare
scp -P 2216 "duongnm@100.92.227.67:backups/clever-skincare/*.dump" /d/backups/clever-skincare/
```

Thư mục `D:\backups` chứa dữ liệu người dùng: không đưa vào git, không chia sẻ.

---

## Phần 6. Cài lại server từ đầu

Chỉ cần khi devbox bị làm mới (mất `~/clever-skincare`). Mất khoảng 30 phút.

**6.1. Gói hệ thống.** Trên server:

```bash
sudo apt update
sudo apt install -y git curl python3-venv python3-pip postgresql libgl1 libglib2.0-0
sudo service postgresql start
```

**6.2. Mã nguồn và thư viện Python.** Trên server:

```bash
git clone https://github.com/nminduo2k5/skin-analyzer-api.git ~/clever-skincare
cd ~/clever-skincare/server
python3 -m venv .venv
.venv/bin/pip install --upgrade pip
.venv/bin/pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
.venv/bin/pip install -r requirements.txt
```

Dòng `torch` phải chạy trước để lấy bản CPU (bản mặc định có CUDA nặng vài GB, không dùng được).

**6.3. Mô hình.** `best.pt` tải từ GitHub Release, trên server:

```bash
cd ~/clever-skincare/server
mkdir -p models
curl -fL -o models/best.pt https://github.com/nminduo2k5/skin-analyzer-api/releases/download/model-v2/best.pt
curl -fL -o models/best.pt.sha256 https://github.com/nminduo2k5/skin-analyzer-api/releases/download/model-v2/best.pt.sha256
(cd models && sha256sum -c best.pt.sha256)
```

Phải ra `best.pt: OK`. Ba tệp còn lại chỉ có trên máy Windows (khoảng 410 MB), trên máy Windows:

```bash
cd /k/DACS/skin-ai/server/models
scp -P 2216 best_p2.pt yolo11x.pt rtdetr_l.pt duongnm@100.92.227.67:clever-skincare/server/models/
```

Kiểm tra trên server:

```bash
cd ~/clever-skincare/server
(cd models && sha256sum -c ../deploy/models.sha256)
ls -lh models/*.pt
```

Phải ra 3 dòng `OK`. Đủ 4 tệp: `best.pt` 113M, `best_p2.pt` 112M, `yolo11x.pt` 110M, `rtdetr_l.pt` 189M.

**6.4. Cơ sở dữ liệu và tệp cấu hình.** Dữ liệu đặt trong `~/pgdata` để không mất khi devbox bị dựng lại. Trên server, chép nguyên khối này (chỉ làm khi chưa có `~/pgdata`):

```bash
B=/usr/lib/postgresql/14/bin
$B/initdb -D ~/pgdata -U duongnm -A scram-sha-256 --auth-local=trust -E UTF8 --locale=C.UTF-8
printf "listen_addresses = '127.0.0.1'\nport = 5432\nunix_socket_directories = '/tmp'\n" >> ~/pgdata/postgresql.conf
$B/pg_ctl -D ~/pgdata -l ~/pgdata/server.log -w start
DB_PASS=$(openssl rand -hex 24)
psql -h /tmp -d postgres -c "CREATE ROLE clever LOGIN PASSWORD '$DB_PASS';"
createdb -h /tmp -O clever clever_skincare
mkdir -p ~/.config/clever-skincare
cat > ~/.config/clever-skincare/api.env <<EOF
DATABASE_URL=postgresql+psycopg://clever:$DB_PASS@127.0.0.1:5432/clever_skincare
GOOGLE_CLIENT_IDS=939603821185-0llv2uesmkqrt46m4gge0evn6njvj3v7.apps.googleusercontent.com
EOF
chmod 600 ~/.config/clever-skincare/api.env
unset DB_PASS
```

- Mật khẩu cơ sở dữ liệu sinh ngẫu nhiên, chỉ nằm trong `api.env`. Không gửi qua chat, không đưa vào git.
- `GOOGLE_CLIENT_IDS` là Web client ID của Google (công khai, không phải bí mật). Xem [DANG_NHAP_GOOGLE.md](DANG_NHAP_GOOGLE.md).
- Bảng tự được tạo khi server chạy lần đầu.

**6.5. Bật server và landing.** Trên server:

```bash
bash ~/clever-skincare/server/deploy/run_container.sh start
mkdir -p ~/landing
```

Rồi trên máy Windows chạy `bash scripts/deploy_landing.sh` (Phần 4) để đưa landing lên.

**6.6. Caddy** (anh leader làm trên `servericlever2`): đường dẫn `/health /analyze /auth/* /me /me/* /history /history/*` chuyển vào cổng `5000` của devbox, giới hạn thân request 15 MB; mọi đường dẫn khác phục vụ tệp tĩnh từ thư mục `/home/duongnm/landing` của devbox.

---

## Phần 7. Đóng gói app

Làm trên máy Windows, trong Git Bash.

### 7.1. Khoá ký app (đã có, không tạo lại)

Khoá ký ở `D:\keys\skinai-upload.jks`, cấu hình trong `K:\DACS\skin-ai\mobile\android\key.properties` (đã gitignore). **Mất khoá này là không cập nhật được app trên Google Play nữa**: giữ bản sao ở nơi an toàn, không đưa vào git, không gửi qua chat.

Dấu vân tay SHA-1 (dùng cho Google Cloud): `8F:FB:D4:3D:17:7F:E9:F1:98:EA:B0:7A:CA:7E:7A:52:0F:7F:3D:59`.

### 7.2. Tăng số phiên bản

Trong `K:\DACS\skin-ai\mobile\pubspec.yaml`, dòng `version:` (hiện là `1.0.4+5`):

- Số sau `+` **phải tăng** mỗi lần phát hành: `1.0.5+6`, `1.0.6+7`...
- Số trước `+` là phiên bản người dùng thấy.
- Số này dùng chung cho cả Android và iPhone (Phần 8).

### 7.3. Build

```bash
export JAVA_HOME="D:/huawei-codearts-check/VisualStudioCode/CodeCheckIDE/tools/huaweiJDK"
cd /k/DACS/skin-ai/mobile
/c/src/flutter/bin/flutter pub get
/c/src/flutter/bin/flutter build apk --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
```

Bản có bản quyền (public key của app trên CMS, xem 9.2):

```bash
/c/src/flutter/bin/flutter build apk --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn --dart-define=LICENSE_PUBLIC_KEY=VsKu5utTU5WSSTIBO89wza1YZeMhDknIHbM7SKvgtzE=
```

Tệp ra: `K:\DACS\skin-ai\mobile\build\app\outputs\flutter-apk\app-release.apk`. Đổi tên theo phiên bản, ví dụ:

```bash
cp /k/DACS/skin-ai/mobile/build/app/outputs/flutter-apk/app-release.apk /k/DACS/skin-ai/mobile/build/app/outputs/flutter-apk/clever-skincare-1.0.5.apk
```

Kiểm tra chữ ký (phải ra SHA-1 `8f:fb:d4:3d:...` ở 7.1):

```bash
"$LOCALAPPDATA/Android/Sdk/build-tools/36.1.0-rc1/apksigner.bat" verify --print-certs /k/DACS/skin-ai/mobile/build/app/outputs/flutter-apk/clever-skincare-1.0.5.apk | grep SHA-1
```

Bản nộp Google Play (`.aab`):

```bash
/c/src/flutter/bin/flutter build appbundle --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
```

Tệp ra: `K:\DACS\skin-ai\mobile\build\app\outputs\bundle\release\app-release.aab`.

### 7.4. Thử trên điện thoại

Cài APK rồi thử đủ:

1. Tắt Wi-Fi, dùng 4G.
2. Chụp hoặc chọn ảnh: có kết quả, ảnh đánh dấu, điểm da.
3. Tạo tài khoản email → đăng xuất → đăng nhập lại → lịch sử còn.
4. Đăng nhập bằng Google.
5. Lưu ảnh kết quả về máy.

### 7.5. Phát APK qua landing

Nút "Tải cho Android" trên landing trỏ tới thư mục Google Drive:
https://drive.google.com/drive/folders/1fAlZKVgqcwJBI2tOkxlS1en9Y-iUqFsw

Tải `clever-skincare-<phiên bản>.apk` lên đó, chuyển bản cũ vào thư mục con để người dùng không tải nhầm. Thư mục phải chia sẻ "Bất kỳ ai có đường liên kết", quyền Người xem.

---

## Phần 8. Build app iPhone (iOS) qua Build Hub công ty

Máy Windows không build được iOS. Công ty có máy Mac ảo dùng chung tên **iClever Build Hub**, điều khiển qua MCP. Không cần SSH hay VNC.

### 8.1. Thông tin

| | Giá trị |
|---|---|
| Dashboard | `https://build.iclever.vn` (chỉ xem trạng thái, lịch sử build, log; **không có nút tải file**) |
| MCP macOS | `https://build.iclever.vn/macos` (Windows/Ubuntu/Android: `/windows`, `/ubuntu`, `/android`, cùng một token) |
| Tài khoản | `duongnm`, vai trò Developer (xem, bật VM, build; không tắt VM, không VNC) |
| Admin | `huanpv` (anh Huân), `namtt` |
| Bot Telegram | `@IiClever_Agent_Bot` (gửi OTP, token, thông báo build) |
| Bộ kit của công ty | `K:\DACS\macos-team-builder-kit\` (README.md, SKILL.md, `macos_team_mcp_client.py`, `win11_team_mcp_client.py`) |
| Máy Mac | `macos-sequoia`: macOS 15.8.3, Intel x86_64, Xcode 26.2 (mặc định) và **Xcode 16.4** ở `/Applications/Xcode-16.4.0.app` |
| Thư mục của mình trên máy Mac | mã: `/Users/duongnm/Work/clever-skincare`, kết quả: `/Users/duongnm/Artifacts`, công cụ: `/Users/duongnm/Envs` |
| Flutter trên máy Mac | `/Users/duongnm/Envs/flutter` (3.38.5, cùng bản máy Windows; script tự cài nếu mất) |
| Script build | `K:\DACS\skin-ai\scripts\build_ios.sh` (gọi `K:\DACS\skin-ai\scripts\build_hub.py`) |
| Tệp ra | `K:\DACS\skin-ai\mobile\build\ios-ipa\clever-skincare-<phiên bản>-unsigned.ipa` |

### 8.2. Lấy token (làm một lần)

1. Mở `https://build.iclever.vn`, đăng nhập tài khoản `duongnm` (mật khẩu do sếp cấp, không ghi vào tài liệu).
2. Lấy Chat ID: trong Telegram tìm `@userinfobot`, bấm **Start**, ghi lại dãy số ở dòng `Id:` (đó là Chat ID).
3. Trong Telegram tìm **`@IiClever_Agent_Bot`** (chữ `I` hoa rồi `i` thường), bấm **Start**. Bỏ bước này web sẽ báo `Bad Request: chat not found`.
4. Trên web, ô "Liên kết & Xác thực Telegram cá nhân": dán Chat ID, bấm **1. Gửi mã xác thực OTP tới Telegram**, nhập mã 6 số bot gửi (hết hạn sau 10 phút), bấm **Xác thực OTP**.
5. Bot nhắn token dạng `mac_duongnm_...`. Lưu vào biến môi trường Windows (PowerShell, thay `<token>`):

   ```powershell
   [Environment]::SetEnvironmentVariable('MACOS_BUILDER_TOKEN', '<token>', 'User')
   ```

6. Kiểm tra (Git Bash):

   ```bash
   MACOS_BUILDER_TOKEN="$(powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('MACOS_BUILDER_TOKEN','User')" | tr -d '\r')" python /k/DACS/skin-ai/scripts/build_hub.py whoami
   ```

   Ra `"user": "duongnm"` là được.

### 8.3. Cài MCP cho Claude Code (làm một lần, đã làm ngày 18/12)

```bash
mkdir -p ~/.claude/skills/macos-team-builder
cp /k/DACS/macos-team-builder-kit/SKILL.md ~/.claude/skills/macos-team-builder/SKILL.md
claude mcp add -s user macos-team-builder -e MACOS_BUILDER_URL=https://build.iclever.vn/macos -- python K:/DACS/macos-team-builder-kit/macos_team_mcp_client.py
claude mcp list
```

- Token **không** ghi vào `C:\Users\HP\.claude.json`: client tự đọc biến môi trường ở 8.2. Đặt token xong phải **tắt hẳn rồi mở lại IDE** thì MCP mới nhận.
- **Sửa bắt buộc trong bộ kit:** Cloudflare chặn client Python gốc (lỗi `HTTP 403: error code: 1010`). Đã thêm User-Agent vào hàm `_headers` trong `K:\DACS\macos-team-builder-kit\macos_team_mcp_client.py` và `K:\DACS\macos-team-builder-kit\win11_team_mcp_client.py`:

  ```python
  h = {"Authorization": f"Bearer {TOKEN}", "User-Agent": "iclever-build-hub-mcp/1.0"}
  ```

  Tải lại bộ kit mới từ công ty thì phải sửa lại dòng này.

### 8.4. Build

```bash
bash /k/DACS/skin-ai/scripts/build_ios.sh
```

Script làm lần lượt (khoảng 5–10 phút):

1. Gom phần cần cho iOS (`lib`, `assets`, `ios`, `pubspec.yaml`, `pubspec.lock`, `l10n.yaml`, `analysis_options.yaml`) vào `K:\DACS\skin-ai\mobile\build\ios-src` (khoảng 4 MB). Upload cả `mobile/` (300+ MB) sẽ bị ngắt kết nối.
2. Giữ chỗ máy build (`acquire_slot`, loại `xcode`); có người đang dùng thì chờ tối đa 15 phút.
3. Upload lên `/Users/duongnm/Work/clever-skincare`.
4. Trên máy Mac:
   - Dùng Xcode 16.4: `DEVELOPER_DIR=/Applications/Xcode-16.4.0.app/Contents/Developer`.
   - Bật Swift Package Manager (`flutter config --enable-swift-package-manager`), **không dùng CocoaPods**: Ruby của máy (2.6) quá cũ để cài CocoaPods.
   - `xcrun simctl runtime match set iphoneos18.5 22G86`: cho iOS SDK 18.5 dùng runtime iOS 18.6 có sẵn. Thiếu bước này Xcode báo `iOS 18.5 is not installed`. Chỉ áp dụng cho tài khoản `duongnm`.
   - `flutter build ios --release --no-codesign --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn`.
   - Gói `build/ios/iphoneos/Runner.app` vào `Payload/` rồi zip thành `/Users/duongnm/Artifacts/clever-skincare-<phiên bản>-unsigned.ipa`.
5. Tải về `K:\DACS\skin-ai\mobile\build\ios-ipa\`: tải vào `K:\DACS\skin-ai\mobile\build\ios-ipa-tmp\`, kiểm tra file zip không hỏng rồi mới chép sang; lỗi mạng thì tự thử lại tối đa 3 lần.
6. Luôn nhả chỗ (`release_slot`), kể cả khi lỗi.

Mỗi lần chạy, bot Telegram nhắn "[Build thành công]" / "[Build thất bại]" kèm số build. Xem log: dashboard → tab **Lịch sử Build** → **Xem log**.

Bản build ngày 18/12: `K:\DACS\skin-ai\mobile\build\ios-ipa\clever-skincare-1.0.4-unsigned.ipa` (9,7 MB, `vn.iclever.skinai` 1.0.4 build 5, iOS 13 trở lên).

### 8.5. Gọi từng lệnh bằng tay (khi cần xem máy Mac)

```bash
export MACOS_BUILDER_TOKEN="$(powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('MACOS_BUILDER_TOKEN','User')" | tr -d '\r')"
python /k/DACS/skin-ai/scripts/build_hub.py queue_status
python /k/DACS/skin-ai/scripts/build_hub.py acquire_slot '{"task_type":"xcode","note":"Clever Skincare"}'
python /k/DACS/skin-ai/scripts/build_hub.py run_shell '{"script":"ls -la ~/Artifacts","timeout":60}'
python /k/DACS/skin-ai/scripts/build_hub.py list_artifacts
python /k/DACS/skin-ai/scripts/build_hub.py download_artifact '{"artifact_rel_path":"clever-skincare-1.0.4-unsigned.ipa","local_dest":"K:/DACS/skin-ai/mobile/build/ios-ipa"}'
python /k/DACS/skin-ai/scripts/build_hub.py release_slot
```

- `run_shell` chạy bằng **zsh**: biến chứa nhiều từ không tự tách như bash.
- Sau `acquire_slot` **luôn** gọi `release_slot`.
- `package_artifact` của hub luôn thêm đuôi `.zip` (ví dụ `clever-skincare-1.0.4.ipa.zip`). Đổi tên bỏ `.zip` là thành `.ipa`.
- File trên máy Mac chỉ tải được qua `download_artifact`; web không có nút tải, không SSH/scp được.

### 8.6. Cài lên iPhone

IPA ở 8.4 **chưa ký**: không cài thẳng lên iPhone được. Quy trình của công ty (tin nhắn của anh Huân):

1. Trên iPhone, mở `https://itms.vinsofts.com` bằng Safari, đăng ký ID máy (UDID).
2. **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển**: bật, khởi động lại máy.
3. Gửi IPA cho sếp/anh Huân. Bên itms ký bằng tài khoản Apple công ty, upload và gửi link. Mình không cần tài khoản itms.
4. Bấm link trên iPhone để cài. Nếu máy hỏi: **Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị** → tin cậy nhà phát triển.

Nếu cần tự ký: xin chứng chỉ `.p12`, provisioning profile (ad-hoc) cho `vn.iclever.skinai` và Team ID, rồi build bằng `flutter build ipa --export-options-plist=...` trên máy Mac.

### 8.7. Đăng nhập Google trên iPhone

Chưa bật. Bản iOS ẩn nút "Tiếp tục với Google" khi build không có `GOOGLE_IOS_CLIENT_ID` (xem `K:\DACS\skin-ai\mobile\lib\services\google_auth.dart`); đăng ký/đăng nhập email vẫn dùng được. Muốn bật:

1. Google Cloud, project `clever-skincare`: tạo OAuth client loại **iOS**, bundle ID `vn.iclever.skinai`, Team ID Apple của công ty.
2. Thêm client ID đó vào dòng `GOOGLE_CLIENT_IDS` trong `/home/duongnm/.config/clever-skincare/api.env` trên server (cách nhau bằng dấu phẩy), rồi `run_container.sh stop` và `start`.
3. Thêm URL scheme (client ID đảo ngược) vào `K:\DACS\skin-ai\mobile\ios\Runner\Info.plist`.
4. Build với `--dart-define=GOOGLE_IOS_CLIENT_ID=<client iOS>`.

---

## Phần 9. Bản quyền (license) qua CMS iClever

Tài liệu gốc của công ty: `license_api/license-api-guide.vi.md` (bản 30/11/2026). Phần này chỉ ghi những gì Clever Skincare dùng.

### 9.1. Cách hoạt động

- App **không bắt buộc tài khoản** để dùng bản quyền. Lần đầu phân tích, app mở màn **Bản quyền**: người dùng bấm **Dùng thử miễn phí** (mỗi máy một lần) hoặc **nhập key** mua từ iClever.
- App gọi `https://license.iclever.vn/api/v1/client/activate-trial` hoặc `activate-key`, nhận **giấy phép** (`payloadJson` + chữ ký Ed25519) và `sessionToken`. App kiểm chữ ký bằng **public key của app** nhúng lúc build, kiểm đúng app, đúng mã thiết bị, đúng nonce; lưu vào máy.
- Mỗi lần `/analyze`, app gửi kèm header `X-License-Payload` (base64 của payloadJson) và `X-License-Signature`. **Máy chủ phân tích** (`server/license_gate.py`) kiểm lại chữ ký bằng cùng public key, kiểm hạn và thời gian ân hạn. Sửa APK cũng không dùng được vì server tự kiểm.
- Giấy phép dùng offline tối đa `graceHours` (server license đặt, mặc định 72 giờ) kể từ lúc cấp; app tự **heartbeat** khi mở để làm mới. Hết ân hạn thì cần mạng.
- Mã thiết bị (`hwid`) là chuỗi ngẫu nhiên app tự tạo và lưu trong bộ nhớ app; gỡ app cài lại sẽ thành máy mới. Chấp nhận giới hạn này.

Mặc định **cả app lẫn server đều tắt** tính năng này:
- App: tắt khi build không truyền `LICENSE_PUBLIC_KEY`.
- Server: tắt khi `api.env` không có `LICENSE_REQUIRED=1`. `/health` có mục `license` cho biết trạng thái.

### 9.2. Đăng ký app trên CMS (làm một lần, cần quyền License Keys)

1. Đăng nhập Google công ty tại `https://cms.iclever.vn`.
2. **License Keys → Sản phẩm & Bảng giá → Đăng ký app**. Điền:
   - slug: `clever-skincare` (phải đúng chữ này, app và server đều dùng)
   - tên: `Clever Skincare`
   - tiền tố key: `CLEV`
   - cách xác thực: `key_only`
   - phiên bản: số trong `mobile/pubspec.yaml` (hiện `1.0.4`)
   - URL tải: `https://clever-skincare.iclever.vn`
   - dùng thử: bật `freeTrialEnabled`, `freeTrialDays` theo sếp (hiện đặt **3** trên CMS, 21/12/2026; app hiển thị theo `planLabel` server trả nên đổi số ngày không cần build lại), `freeTrialAiQuotaUsd` = 0 (app không dùng AI chat/OCR của license server)
3. Gửi đăng ký. App ở trạng thái PENDING; nhắn Super Admin (anh Huân `huanpv` hoặc `namtt`) duyệt. Không tự sửa `approval_status`.
4. Sau khi duyệt, mở app trong CMS và chép **public key** (`ed25519_public_key`): chuỗi Base64 **44 ký tự** (khoá Ed25519 32 byte thô, như license server hiển thị; dạng DER SPKI 60 ký tự cũng dùng được). Đây **không phải bí mật**, được phép ghi vào lệnh build và `api.env`.
   - App đã duyệt ngày 21/12/2026. Public key của Clever Skincare: `VsKu5utTU5WSSTIBO89wza1YZeMhDknIHbM7SKvgtzE=`
5. Tạo gói giá (ví dụ `Gói 30 ngày`, planType `1_month`, `maxDevices` 1–2, `priceVnd` theo sếp, `aiQuotaUsd` 0). Cấp key: **License Keys → Cấp key**, chọn đúng app, số lượng 1–50. Key chỉ hiện lúc cấp; gửi cho khách qua kênh an toàn, không dán vào chat nhóm hay tài liệu.

### 9.3. Bật trên server (sau khi có public key)

Devbox hiện **chưa có** `server/license_gate.py` (nhánh chưa merge, code server trên đó là bản chép tay, xem 3.1). Chép 3 tệp từ máy mình trước (chạy trong Git Bash):

```bash
cd /k/DACS/skin-ai/server
scp -P 2216 license_gate.py api_server.py requirements.txt duongnm@100.92.227.67:clever-skincare/server/
```

Gói `cryptography` đã có sẵn trong venv của devbox (bản 51.0.1), không cần cài thêm; chạy `pip install -r requirements.txt` thừa cũng không sao. Sau khi PR merge thì bước chép này thay bằng 3.2.

Rồi thêm vào `/home/duongnm/.config/clever-skincare/api.env`:

```
LICENSE_PRODUCT_ID=clever-skincare
LICENSE_PUBLIC_KEY=VsKu5utTU5WSSTIBO89wza1YZeMhDknIHbM7SKvgtzE=
```

Chưa thêm `LICENSE_REQUIRED=1` vội. Rồi `run_container.sh restart` (server tắt khoảng 1 phút), kiểm `curl -s https://clever-skincare.iclever.vn/health` thấy `"license":{"configured":true,"required":false,...}` và `/auth/google` vẫn trả 401.

Public key đã được **kiểm chứng ngày 21/12/2026** bằng một license thật cấp trên CMS: chữ ký license server ký khớp với khoá ở 9.2, và `license_gate` cho qua giấy phép thật, từ chối chữ ký sửa. **Bước này đã làm trên devbox ngày 21/12/2026**: `api.env` có 2 biến trên, `/health` báo `configured: true`.

### 9.4. Phát hành app có bản quyền

1. Build APK với `--dart-define=LICENSE_PUBLIC_KEY=...` (7.3). iOS: `LICENSE_PUBLIC_KEY=VsKu5utTU5WSSTIBO89wza1YZeMhDknIHbM7SKvgtzE= bash /k/DACS/skin-ai/scripts/build_ios.sh`.
2. Thử trên điện thoại: tab **Tài khoản** phải có mục **Bản quyền** ghi "Chưa kích hoạt". Bấm phân tích → màn Bản quyền → **Dùng thử miễn phí** → phân tích được. Trên CMS, License Keys của app phải thấy license Free Trial mới với thiết bị đang active.
3. Thử key: cấp 1 key thử trên CMS, nhập vào app, kiểm "Đã kích hoạt"; thu hồi key đó trên CMS, bấm **Làm mới** trong app phải báo hết hạn. Xoá license thử sau khi xong. Key nào đã kích hoạt trên máy thử (kể cả key dùng kiểm chứng 21/12) phải **Reset thiết bị** trên CMS trước khi giao cho khách, vì gói 1 máy đã bị máy thử chiếm chỗ.
4. Đưa APK lên Drive, cập nhật landing (Phần 4).

### 9.5. Bắt buộc bản quyền trên server

Chỉ làm khi phần lớn người dùng đã cài bản app mới (bản cũ không gửi giấy phép sẽ bị từ chối với mã `license_required`). Thêm `LICENSE_REQUIRED=1` vào `api.env`, rồi `run_container.sh restart`. Kiểm:

```bash
curl -s -o /dev/null -w "%{http_code}\n" -X POST -H "Content-Type: application/json" -d '{"image":"x"}' https://clever-skincare.iclever.vn/analyze
```

Phải ra `403`. Muốn tắt gấp: xoá dòng `LICENSE_REQUIRED` rồi `restart`.

### 9.6. Vận hành

- Xem license, thiết bị, thu hồi, gia hạn, reset thiết bị: **License Keys** trên CMS. Reset thiết bị buộc khách kích hoạt lại.
- Khách hết số máy (`maxDevices`): trên CMS gỡ thiết bị cũ của license đó.
- Khách đổi điện thoại: cũng gỡ thiết bị cũ rồi nhập lại key trên máy mới. Dùng thử không chuyển máy được.
- Public key thay đổi (chỉ khi app bị tạo lại trên CMS): phải build lại app **và** đổi `LICENSE_PUBLIC_KEY` trên server cùng lúc.
- Mã lỗi server trả cho app: `license_required`, `license_invalid`, `license_expired`, `license_stale` (quá ân hạn, cần heartbeat), `license_unavailable` (server bật bắt buộc nhưng thiếu cấu hình).

## Sự cố thường gặp

| Hiện tượng | Cách xử lý |
|---|---|
| App báo không kết nối được máy chủ | Máy Windows: `curl -s https://clever-skincare.iclever.vn/health`. Ra `502`: vào server chạy `run_container.sh start` |
| `start` báo "Không lên được" | Trên server: `tail -n 80 ~/clever-skincare/server/server.log` |
| Log có `FileNotFoundError: models/...pt` | Thiếu tệp mô hình: làm lại 6.3 |
| `/health` có `"database": "unavailable"` | Trên server: `sudo service postgresql start` rồi `run_container.sh stop` và `start` |
| Log có `Killed` | Thiếu RAM: trên server `free -h`, báo anh leader |
| `/auth/google` báo `google_disabled` | `api.env` thiếu dòng `GOOGLE_CLIENT_IDS`: làm lại 6.4 (chỉ phần `GOOGLE_CLIENT_IDS`) rồi `stop`, `start` |
| Ổ đĩa đầy | Ổ `/home/duongnm` dùng chung với máy chủ vật lý (còn khoảng 33 GB): trên server `df -h ~`, xoá `~/landing-backups` cũ hoặc báo anh leader |
| Build báo `Keystore file ... not found` | Sai `storeFile` trong `mobile/android/key.properties` |
| Cài APK báo "xung đột gói" | Gỡ bản cũ trên điện thoại (khác khoá ký) rồi cài lại |
| **iOS:** `MACOS_BUILDER_TOKEN environment variable is not set` | Chưa làm 8.2 bước 5, hoặc IDE chưa mở lại sau khi đặt token. Script `build_ios.sh` tự đọc token nên không cần mở lại IDE |
| **iOS:** `HTTP 403: error code: 1010` | Cloudflare chặn client Python: thêm User-Agent như 8.3 |
| **iOS:** web báo `Bad Request: chat not found` khi gửi OTP | Chưa bấm Start với `@IiClever_Agent_Bot` (8.2 bước 3) |
| **iOS:** `SSH key missing for macOS user duongnm` | Tài khoản macOS chưa được cấp khoá: báo anh Huân (`huanpv`). Ngày 18/12 anh đã sửa |
| **iOS:** upload báo `ConnectionAbortedError` / `10053` | Gói quá lớn: dùng `build_ios.sh` (chỉ gửi phần cần), đừng upload cả `mobile/` |
| **iOS:** `iOS 26.2 is not installed` / `iOS 18.5 is not installed` / `Found no destinations` | Phải dùng Xcode 16.4 + lệnh `simctl runtime match set` (8.4 bước 4) |
| **iOS:** `requires a selected Development Team` khi `flutter build ipa` | Không có chứng chỉ Apple: dùng `flutter build ios --no-codesign` như script. Lỗi thật thường nằm trên, chạy thêm `-v` để xem |
| **iOS:** `gem install cocoapods` lỗi `requires Ruby version >= 3.x` | Không cần CocoaPods: bật Swift Package Manager (8.4) |
| **iOS:** `TimeoutError: The read operation timed out` lúc tải | Mạng chập chờn. Script tự thử lại; vẫn lỗi thì chạy lệnh `download_artifact` ở 8.5. File gốc vẫn còn trên máy Mac |
| **iOS:** `vm_status` / `toolchain_info` trả `HTTP 500` | Lỗi phía hub, bỏ qua; dùng `whoami` (có `vm_state`) và `run_shell` |
| **License:** `activate-trial` trả 404 `Sản phẩm chưa được duyệt` | App chưa đăng ký/duyệt trên CMS (9.2), hoặc sai slug `clever-skincare` |
| **License:** app báo "Máy này đã dùng thử rồi" | Đúng thiết kế (một lần/máy). Khách cần key; hoặc admin xoá license trial của thiết bị đó trên CMS để thử lại |
| **License:** `/analyze` trả 503 `license_unavailable` | `api.env` có `LICENSE_REQUIRED=1` nhưng thiếu `LICENSE_PUBLIC_KEY`: bổ sung (9.3) hoặc bỏ `LICENSE_REQUIRED` |
| **License:** app kích hoạt được nhưng `/analyze` báo giấy phép không hợp lệ | Public key trong app và trên server khác nhau: so `LICENSE_PUBLIC_KEY` lúc build với `api.env` |
| **License:** `license_stale` dù máy có mạng | Giờ máy chủ phân tích lệch: trên devbox `date -u`; hoặc `LICENSE_MAX_GRACE_HOURS` quá thấp |
| `start` báo `Đang chạy (pid ...)` ngay sau `stop`, rồi server tắt hẳn | gunicorn chưa thoát xong lúc `start`. Chờ `status` báo `Không chạy` rồi `start` lại, hoặc dùng `restart` (script từ 21/12) |
| **License:** script Python gọi `license.iclever.vn` bị 403 `error code: 1010` | Cloudflare chặn User-Agent `Python-urllib`. Đặt header `User-Agent` riêng (ví dụ `CleverSkincare/1.0.5`). App Flutter và curl không bị chặn |

## Việc còn thiếu

- **Tự bật server khi devbox bị dựng lại** (đã xử lý 19/12): lệnh tự khởi động của leader chạy từ ngoài container và vẫn gọi gunicorn của **bản cũ** trong `/home/duongnm/skin-analyzer-api/server`. Leader để mình tự xử lý, nên đã đặt `/home/duongnm/skin-analyzer-api/server/gunicorn.conf.py`; bản sao trong repo là `server/deploy/autostart_gunicorn.conf.py`.
  - Cách hoạt động: gunicorn tự đọc file này trước khi chạy, file chuyển sang `bash /home/duongnm/clever-skincare/server/deploy/run_container.sh start`. Script tự cài lại `postgresql`, `libgl1` nếu thiếu, bật cơ sở dữ liệu từ `~/pgdata`, rồi bật bản mới trên cổng 5000.
  - Nhật ký: `/home/duongnm/clever-skincare/server/autostart.log`.
  - File nằm trong home nên dựng lại vẫn còn. Lần đầu sau khi dựng lại, app báo lỗi khoảng 2–3 phút trong lúc cài gói.
  - Muốn chạy bản cũ (rollback): đặt `CLEVER_USE_OLD_BUILD=1` khi chạy gunicorn, hoặc đổi tên file.
  - Sau mỗi lần dựng lại nên kiểm tra: `/auth/google` phải trả 401 (404 là đang chạy bản cũ).
- **Sao lưu tự động**: chưa có, đang làm tay (Phần 5).
- `/analyze` chưa giới hạn số lần gọi: trước khi quảng bá rộng nên thêm giới hạn tần suất.
- Chưa có quên mật khẩu qua email (T-28, cần SMTP công ty).
- **iPhone**: IPA 1.0.4 đã build (chưa ký), chờ sếp/anh Huân ký và đẩy lên itms (8.6). Đăng nhập Google trên iOS chưa bật (8.7).
- **Bản quyền** (Phần 9, code xong 21/12, test đạt): app `clever-skincare` đã đăng ký và được duyệt trên CMS ngày 21/12, public key (9.2) đã kiểm chứng bằng 1 license thật cùng ngày, server devbox đã có `LICENSE_PUBLIC_KEY` (9.3, 21/12), APK và IPA 1.0.5 đã build. Việc tiếp: thử bản 1.0.5 trên điện thoại rồi đưa lên Drive, cập nhật landing (9.4) → sau vài tuần bật `LICENSE_REQUIRED=1` (9.5). Giá gói và số ngày dùng thử chờ sếp quyết.
- Báo anh leader: bộ kit gốc bị Cloudflare chặn (8.3); Xcode 26.2 trên máy Mac thiếu gói iOS 26.2.

## Bảo mật cần nhớ

- Không bao giờ commit hoặc gửi qua chat: `mobile/android/key.properties`, `*.jks`, `~/.config/clever-skincare/api.env`, mật khẩu cơ sở dữ liệu, tệp `.dump` sao lưu.
- Token Build Hub (`MACOS_BUILDER_TOKEN`) và mật khẩu `build.iclever.vn`: chỉ để trong biến môi trường Windows, không ghi vào repo hay tài liệu (repo là public). Lộ token thì vào dashboard xin cấp lại.
- Ảnh trong tập dữ liệu là riêng tư: không đưa lên git, landing hay tài liệu quảng cáo.
- License key của khách (`CLEV-...`) chỉ hiện một lần lúc cấp trên CMS: không dán vào chat, tài liệu, log hay ảnh chụp màn hình. Public key Ed25519 của app thì công khai được.
