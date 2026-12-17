# Triển khai Clever Skincare từ A đến Z

Tài liệu này ghi đúng cách server đang chạy thật (cập nhật 17/12/2026). Mọi lệnh chép-dán là chạy được, không có chỗ phải tự điền.

- Lệnh ghi **"Trên máy Windows"**: chạy trong **Git Bash** (cửa sổ có dấu nhắc `HP@DESKTOP-... MINGW64`).
- Lệnh ghi **"Trên server"**: chạy sau khi đã SSH vào (dấu nhắc `duongnm@42722a6cef17`).

## Thông tin máy chủ

| | Giá trị |
|---|---|
| Tên miền | `https://clever-skincare.iclever.vn` |
| Lệnh vào server | `ssh -p 2216 duongnm@100.92.227.67` |
| Mạng | Tailscale, tài khoản **congty**, tailnet `namto908.github` |
| Máy chủ vật lý | `servericlever2` (IP công khai `14.225.83.198`), chạy Caddy, do anh leader quản lý |
| Devbox (container) của mình | hostname `42722a6cef17`, Ubuntu 22.04, 20 CPU, 47 GB RAM, sudo không cần mật khẩu, **không có systemd, không có cron** |
| Mã nguồn server | `/home/duongnm/clever-skincare` (repo `nminduo2k5/skin-analyzer-api`) |
| Cổng server Python | `5000` |
| Tệp cấu hình bí mật | `/home/duongnm/.config/clever-skincare/api.env` (chỉ mình đọc được) |
| Cơ sở dữ liệu | PostgreSQL 14 trong devbox, database `clever_skincare`, user `clever` |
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

Thấy dấu nhắc `duongnm@42722a6cef17:~$` là vào được. Gõ `exit` để thoát.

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
bash ~/clever-skincare/server/deploy/run_container.sh stop      # tắt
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
bash server/deploy/run_container.sh stop
bash server/deploy/run_container.sh start
```

- Dòng `pip install` chỉ cần khi `server/requirements.txt` đổi. Chạy thừa cũng không sao.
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

**6.4. Cơ sở dữ liệu và tệp cấu hình.** Trên server, chép nguyên khối này:

```bash
DB_PASS=$(openssl rand -hex 24)
sudo -u postgres psql -c "CREATE USER clever WITH PASSWORD '$DB_PASS';"
sudo -u postgres createdb -O clever clever_skincare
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

Trong `mobile/pubspec.yaml`, dòng `version:` (hiện là `1.0.2+3`):

- Số sau `+` **phải tăng** mỗi lần phát hành: `1.0.3+4`, `1.0.4+5`...
- Số trước `+` là phiên bản người dùng thấy.

### 7.3. Build

```bash
export JAVA_HOME="D:/huawei-codearts-check/VisualStudioCode/CodeCheckIDE/tools/huaweiJDK"
cd /k/DACS/skin-ai/mobile
/c/src/flutter/bin/flutter pub get
/c/src/flutter/bin/flutter build apk --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
```

Tệp ra: `K:\DACS\skin-ai\mobile\build\app\outputs\flutter-apk\app-release.apk`. Đổi tên theo phiên bản, ví dụ:

```bash
cp build/app/outputs/flutter-apk/app-release.apk build/app/outputs/flutter-apk/clever-skincare-1.0.3.apk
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

## Việc còn thiếu

- **Tự bật server khi devbox khởi động lại**: chưa có (không có systemd, cron). Nhờ anh leader thêm lệnh `bash /home/duongnm/clever-skincare/server/deploy/run_container.sh start` (chạy bằng user `duongnm`) vào phần khởi động của container.
- **Sao lưu tự động**: chưa có, đang làm tay (Phần 5).
- `/analyze` chưa giới hạn số lần gọi: trước khi quảng bá rộng nên thêm giới hạn tần suất.
- Chưa có quên mật khẩu qua email (T-28, cần SMTP công ty).

## Bảo mật cần nhớ

- Không bao giờ commit hoặc gửi qua chat: `mobile/android/key.properties`, `*.jks`, `~/.config/clever-skincare/api.env`, mật khẩu cơ sở dữ liệu, tệp `.dump` sao lưu.
- Ảnh trong tập dữ liệu là riêng tư: không đưa lên git, landing hay tài liệu quảng cáo.
