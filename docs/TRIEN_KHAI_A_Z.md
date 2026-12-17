# Triển khai Clever Skincare từ A đến Z

Hướng dẫn đưa server phân tích da lên máy chủ công ty và đóng gói app dùng địa chỉ chính thức:

```
API_BASE_URL=https://clever-skincare.iclever.vn
```

Sau khi làm xong, app trên điện thoại chạy được kể cả khi máy tính cá nhân tắt (không cần ngrok nữa).

## Mô hình chạy

Landing và API dùng chung một tên miền, trên máy chủ `14.225.83.198` (Caddy đang chạy landing ở đây):

```
Điện thoại ──HTTPS──► Caddy (clever-skincare.iclever.vn)
                        ├─ /analyze, /health, /auth/*, /me, /history ─► gunicorn 127.0.0.1:5100 (server Python, 4 mô hình)
                        │                                                   └─► PostgreSQL 127.0.0.1:5432 (tài khoản, lịch sử)
                        └─ mọi đường dẫn khác ─► landing (HTML tĩnh, như hiện nay)
```

- Server Python và PostgreSQL chỉ nghe ở `127.0.0.1`: không mở thêm cổng nào ra Internet, Caddy lo HTTPS.
- Các đường dẫn API không trùng tệp nào của landing nên landing vẫn chạy như cũ.

## Cần có trước khi bắt đầu

| Thứ cần | Lấy ở đâu |
|---|---|
| Quyền SSH (có `sudo`) vào `14.225.83.198` | Anh leader / quản lý máy chủ |
| PR #8 (tài khoản + 4 mô hình) đã merge vào `main` | GitHub. GitGuardian báo 2 cảnh báo nhầm ở PR này: vào dashboard GitGuardian đánh dấu "False positive" trước khi merge |
| Thay đổi giao diện mới đã commit + merge | Bạn tự commit (nhánh riêng + PR) |
| 3 tệp mô hình chỉ có trên máy bạn: `best_p2.pt`, `yolo11x.pt`, `rtdetr_l.pt` (trong `K:\DACS\skin-ai\server\models\`) | Chép lên ở bước 5 |
| Máy chủ còn trống: tối thiểu 2 vCPU, **3 GB RAM** rảnh, **8 GB ổ đĩa** | Kiểm tra ở bước 1 |

Quy ước trong tài liệu:

- Dòng bắt đầu bằng `$` chạy **trên máy chủ** (qua SSH). Không gõ dấu `$`.
- Dòng bắt đầu bằng `>` chạy **trên máy Windows của bạn** (cmd). Không gõ dấu `>`.
- `TEN_SSH` là tên đăng nhập SSH được cấp.

---

## Phần 1 — Đưa server lên máy chủ

### Cách nhanh: một lệnh

Khi đã có quyền SSH (bước 0) và code mới nhất đã merge vào `main`, trên máy Windows:

```
> cd /d K:\DACS\skin-ai
> scripts\deploy_server.bat
```

Máy chủ: `duongnm@100.92.227.67` (tên `servericlever2`, chính là máy chạy landing), cổng SSH `22`. Đây là địa chỉ trong mạng **Tailscale** của công ty (`namto908.github`): máy Windows phải cài Tailscale, đăng nhập và chọn đúng mạng này (không phải mạng cá nhân), được chủ mạng duyệt, thì mới kết nối được. Thử: `ssh duongnm@100.92.227.67`. Cổng 2216 không mở qua Tailscale.

Khi PR chưa merge vào `main`, chọn nhánh: `scripts\deploy_server.bat models feat/accounts-ensemble`.

Lệnh này chép 3 tệp mô hình và [server/deploy/setup_server.sh](../server/deploy/setup_server.sh) lên máy chủ rồi tự làm bước 1–8 và 11 bên dưới: kiểm tra máy, cài gói, tải mã nguồn, cài Python, kiểm tra SHA256 mô hình, tạo PostgreSQL với mật khẩu ngẫu nhiên, chạy dịch vụ, kiểm tra `/health`, đặt lịch sao lưu. Chạy lại nhiều lần được. Lần cập nhật sau dùng `scripts\deploy_server.bat nomodels` để khỏi chép lại mô hình.

Việc duy nhất phải làm tay là **bước 9 (Caddy)**: script in sẵn đoạn cấu hình cần thêm. Rồi kiểm tra như bước 10.

Các bước dưới đây là phần script làm, để đọc hiểu hoặc làm tay khi script báo lỗi.

### Bước 0. Tạo khoá SSH (làm một lần)

Máy chủ chỉ cho đăng nhập bằng khoá SSH, không dùng mật khẩu. Trên Windows:

```
> ssh-keygen -t ed25519 -f "%USERPROFILE%\.ssh\id_ed25519"
> type "%USERPROFILE%\.ssh\id_ed25519.pub"
```

- Gửi cho quản lý máy chủ **chỉ dòng in ra từ tệp `.pub`** (khoá công khai, bắt đầu bằng `ssh-ed25519`), nhờ thêm vào tài khoản của bạn và báo lại tên đăng nhập (`TEN_SSH`).
- Tệp `id_ed25519` (không có `.pub`) là khoá bí mật: không gửi cho ai, không đưa vào git.
- Lần đầu kết nối, SSH hỏi xác nhận "fingerprint" của máy chủ: nhờ quản lý xác nhận đúng dấu vân tay đó trước khi gõ `yes`.

### Bước 1. Vào máy chủ và kiểm tra

```
> ssh TEN_SSH@14.225.83.198
```

```
$ nproc                       # số CPU, cần >= 2
$ free -h                     # cột "available" cần >= 3 GB
$ df -h /                     # cột "Avail" cần >= 8 GB
$ python3 --version           # 3.10 trở lên
$ sudo ss -ltnp | grep -E ':5100|:5432'   # không ra gì = cổng còn trống
$ systemctl status caddy --no-pager       # "active (running)" = Caddy cài trực tiếp
```

- Nếu RAM thiếu: xem mục "Chạy ít mô hình hơn" ở cuối.
- Nếu `systemctl status caddy` báo không có service mà Caddy chạy trong Docker (`docker ps` thấy caddy): **dừng lại, hỏi anh leader** cách sửa cấu hình. Bước 9 viết cho Caddy cài trực tiếp.
- Nếu cổng 5100 đã có chương trình khác: chọn cổng khác (vd 5101) và đổi ở bước 7 và 9.

### Bước 2. Cài các gói hệ thống

```
$ sudo apt update
$ sudo apt install -y git python3-venv python3-pip postgresql libgl1 libglib2.0-0
```

### Bước 3. Tạo tài khoản chạy dịch vụ và tải mã nguồn

Chạy server bằng một tài khoản riêng không có quyền `sudo`:

```
$ sudo useradd --system --create-home --home-dir /opt/clever-skincare --shell /usr/sbin/nologin clever
$ sudo -u clever git clone https://github.com/nminduo2k5/skin-analyzer-api.git /opt/clever-skincare/app
$ cd /opt/clever-skincare/app && sudo -u clever git log -1 --oneline   # phải là commit mới nhất của main
```

Repo đang ở chế độ **public** nên clone không cần đăng nhập. (Nên cân nhắc chuyển sang private; khi đó cần deploy key.)

### Bước 4. Cài thư viện Python

Cài PyTorch bản CPU trước. Nếu không, pip tải bản có CUDA nặng vài GB và không dùng được trên máy không có GPU:

```
$ cd /opt/clever-skincare/app/server
$ sudo -u clever python3 -m venv .venv
$ sudo -u clever .venv/bin/pip install --upgrade pip
$ sudo -u clever .venv/bin/pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
$ sudo -u clever .venv/bin/pip install -r requirements.txt
```

Mất khoảng 5–15 phút tuỳ mạng.

### Bước 5. Đưa 4 tệp mô hình lên

`best.pt` tải từ GitHub Release (kèm kiểm tra SHA256):

```
$ cd /opt/clever-skincare/app/server
$ sudo -u clever mkdir -p models
$ sudo -u clever curl -fL -o models/best.pt https://github.com/nminduo2k5/skin-analyzer-api/releases/download/model-v2/best.pt
$ sudo -u clever curl -fL -o models/best.pt.sha256 https://github.com/nminduo2k5/skin-analyzer-api/releases/download/model-v2/best.pt.sha256
$ (cd models && sha256sum -c best.pt.sha256)     # phải ra "best.pt: OK"
```

3 tệp còn lại chép từ máy bạn (mở **cửa sổ cmd mới** trên Windows, không phải cửa sổ SSH):

```
> cd /d K:\DACS\skin-ai\server\models
> scp best_p2.pt yolo11x.pt rtdetr_l.pt TEN_SSH@14.225.83.198:/tmp/
```

Khoảng 430 MB. Quay lại cửa sổ SSH:

```
$ sudo mv /tmp/best_p2.pt /tmp/yolo11x.pt /tmp/rtdetr_l.pt /opt/clever-skincare/app/server/models/
$ sudo chown clever:clever /opt/clever-skincare/app/server/models/*
$ ls -lh /opt/clever-skincare/app/server/models/
```

Phải thấy đủ 4 tệp: `best.pt` ~113M, `best_p2.pt` ~111M, `yolo11x.pt` ~109M, `rtdetr_l.pt` ~189M.

> Về sau nên đưa 3 tệp này lên GitHub Release `model-v3` (việc T-23) để không phụ thuộc máy bạn.

### Bước 6. Tạo cơ sở dữ liệu PostgreSQL

Tạo một mật khẩu ngẫu nhiên. Chỉ dùng chữ và số để khỏi phải mã hoá trong URL:

```
$ DB_PASS=$(openssl rand -hex 24)
$ sudo -u postgres psql -c "CREATE USER clever WITH PASSWORD '$DB_PASS';"
$ sudo -u postgres createdb -O clever clever_skincare
```

Ghi cấu hình vào tệp môi trường, chỉ root đọc được:

```
$ sudo mkdir -p /etc/clever-skincare
$ echo "DATABASE_URL=postgresql+psycopg://clever:$DB_PASS@127.0.0.1:5432/clever_skincare" | sudo tee /etc/clever-skincare/api.env > /dev/null
$ sudo chmod 600 /etc/clever-skincare/api.env
$ unset DB_PASS
```

- **Không** gửi mật khẩu này qua chat, không đưa vào git. Cần xem lại thì `sudo cat /etc/clever-skincare/api.env`.
- Không mở cổng 5432 ra ngoài (mặc định PostgreSQL chỉ nghe `localhost`, giữ nguyên).
- Bảng tự được tạo khi server khởi động lần đầu.

### Bước 7. Chạy thử bằng tay

```
$ cd /opt/clever-skincare/app/server
$ sudo bash -c 'set -a; . /etc/clever-skincare/api.env; set +a; exec sudo -E -u clever .venv/bin/gunicorn -w 1 --threads 2 --timeout 120 -b 127.0.0.1:5100 api_server:app'
```

Đợi đến khi log báo đã nạp mô hình (khoảng 30–60 giây). Mở **cửa sổ SSH thứ hai**:

```
$ curl -s http://127.0.0.1:5100/health
```

Kết quả đúng: `"status": "ok"`, danh sách `models` có đủ 4 tệp, `"classes_match": true`, `"database": "ok"`. Xong thì quay lại cửa sổ đầu, bấm `Ctrl+C` để tắt.

Lỗi hay gặp ở bước này: xem bảng "Sự cố" cuối tài liệu.

### Bước 8. Cho server tự chạy (systemd)

```
$ sudo tee /etc/systemd/system/clever-skincare-api.service > /dev/null <<'EOF'
[Unit]
Description=Clever Skincare API
After=network.target postgresql.service

[Service]
User=clever
Group=clever
WorkingDirectory=/opt/clever-skincare/app/server
EnvironmentFile=/etc/clever-skincare/api.env
ExecStart=/opt/clever-skincare/app/server/.venv/bin/gunicorn -w 1 --threads 2 --timeout 120 -b 127.0.0.1:5100 api_server:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
$ sudo systemctl daemon-reload
$ sudo systemctl enable --now clever-skincare-api
$ sudo systemctl status clever-skincare-api --no-pager
$ sleep 60; curl -s http://127.0.0.1:5100/health
```

- Giữ `-w 1`: mỗi worker nạp lại cả 4 mô hình (~1,5–1,8 GB RAM), và khoá đăng nhập sai nằm trong bộ nhớ tiến trình.
- Xem log: `sudo journalctl -u clever-skincare-api -f`.

### Bước 9. Mở API ra tên miền qua Caddy

Sao lưu cấu hình trước khi sửa (máy này còn chạy site khác như `invoice-scanner`):

```
$ sudo cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.bak-$(date +%F)
$ sudo nano /etc/caddy/Caddyfile
```

Tìm khối `clever-skincare.iclever.vn { ... }`. **Giữ nguyên dòng `root ...` đang có** (đường dẫn thư mục landing). Sửa khối này thành dạng:

```
clever-skincare.iclever.vn {
	encode gzip

	header {
		X-Content-Type-Options nosniff
		X-Frame-Options DENY
		Referrer-Policy strict-origin-when-cross-origin
		Strict-Transport-Security "max-age=31536000"
	}

	@api path /health /analyze /auth/* /me /me/* /history /history/*
	handle @api {
		request_body {
			max_size 15MB
		}
		reverse_proxy 127.0.0.1:5100
	}

	handle {
		root * /DUONG/DAN/LANDING/DANG/CO
		file_server
	}
}
```

Không đụng tới khối của site khác. Kiểm tra rồi nạp lại (reload không làm rớt các site đang chạy):

```
$ sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
$ sudo systemctl reload caddy
```

Nếu `validate` báo lỗi: sửa lại hoặc khôi phục bằng `sudo cp /etc/caddy/Caddyfile.bak-NGAY /etc/caddy/Caddyfile`.

### Bước 10. Kiểm tra từ bên ngoài

Trên máy Windows:

```
> curl https://clever-skincare.iclever.vn/health
> curl -I https://clever-skincare.iclever.vn/
> curl -I https://clever-skincare.iclever.vn/privacy.html
```

- `/health` trả JSON như bước 7.
- Hai dòng sau trả `200`: landing vẫn bình thường.
- Mở `https://clever-skincare.iclever.vn/` trên trình duyệt xem landing không đổi.

### Bước 11. Sao lưu cơ sở dữ liệu hằng ngày

Giữ 30 ngày, khớp cam kết ở trang `xoa-tai-khoan.html`:

```
$ sudo mkdir -p /var/backups/clever-skincare
$ sudo chown postgres:postgres /var/backups/clever-skincare
$ sudo chmod 700 /var/backups/clever-skincare
$ echo "15 2 * * * postgres pg_dump -Fc clever_skincare > /var/backups/clever-skincare/clever_\$(date +\%F).dump && find /var/backups/clever-skincare -name 'clever_*.dump' -mtime +30 -delete" | sudo tee /etc/cron.d/clever-skincare-backup > /dev/null
```

Chạy thử một lần: `sudo -u postgres pg_dump -Fc clever_skincare > /dev/null && echo OK`.

Bản sao lưu nằm cùng máy: nên nhờ quản lý chép định kỳ sang nơi khác.

---

## Phần 2 — Đóng gói app

Làm trên máy Windows, trong thư mục `K:\DACS\skin-ai\mobile`. Nếu `flutter` chưa có trong PATH, thay `flutter` bằng `C:\src\flutter\bin\flutter`.

### Bước 12. Khoá ký app (làm một lần duy nhất)

Bản cài từ Google Play bắt buộc được ký bằng khoá riêng của công ty. **Mất khoá này là không cập nhật được app trên Play nữa**: cất bản sao ở nơi an toàn (két, ổ mã hoá), không đưa vào git.

```
> mkdir D:\keys
> "%JAVA_HOME%\bin\keytool" -genkey -v -keystore D:\keys\skinai-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Lệnh sẽ hỏi mật khẩu (tự đặt, ghi vào trình quản lý mật khẩu) và thông tin tổ chức: `Công ty Cổ phần iClever`, `VN`.

Sửa tệp `mobile\android\key.properties` (đã gitignore), thay giá trị mẫu bằng thật:

```
storePassword=MAT_KHAU_DA_DAT
keyPassword=MAT_KHAU_DA_DAT
keyAlias=upload
storeFile=D:/keys/skinai-upload.jks
```

### Bước 13. Tăng số phiên bản

Trong `mobile\pubspec.yaml`, dòng `version: 1.0.0+1`:

- Số sau `+` (build) **phải tăng** mỗi lần gửi bản mới lên Play: `1.0.0+2`, `1.0.0+3`…
- Số trước `+` là phiên bản người dùng thấy, tăng khi có thay đổi đáng kể.

### Bước 14. Build

```
> cd /d K:\DACS\skin-ai\mobile
> flutter pub get
> flutter build apk --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
```

Tệp ra: `mobile\build\app\outputs\flutter-apk\app-release.apk` (để cài trực tiếp, gửi thử nghiệm).

Bản nộp Google Play (định dạng `.aab`):

```
> flutter build appbundle --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
```

Tệp ra: `mobile\build\app\outputs\bundle\release\app-release.aab`.

- Nên luôn ghi rõ `--dart-define=API_BASE_URL=...`. Nếu quên, bản release vẫn dùng mặc định `https://clever-skincare.iclever.vn` (trong `mobile/lib/app_config.dart`).
- Viết đúng `https://`, không có `/` ở cuối.

### Bước 15. Thử trên điện thoại

Gỡ bản cũ (bản build bằng ngrok) trước, vì khác khoá ký sẽ không cài đè được. Cài `app-release.apk` rồi thử đủ:

1. Tắt máy tính của bạn (hoặc tắt server + ngrok) để chắc app dùng máy chủ công ty.
2. Chụp / chọn ảnh → có kết quả, ảnh đánh dấu, điểm (~10–25 giây).
3. Tạo tài khoản → đăng xuất → đăng nhập lại → lịch sử còn.
4. Thử bằng 4G (không Wi-Fi công ty).
5. Lưu ảnh kết quả về máy.

---

## Phần 3 — Cập nhật về sau

**Server** (khi `main` có mã mới):

```
$ cd /opt/clever-skincare/app && sudo -u clever git pull
$ sudo -u clever server/.venv/bin/pip install -r server/requirements.txt   # chỉ khi requirements.txt đổi
$ sudo systemctl restart clever-skincare-api
$ sleep 60; curl -s http://127.0.0.1:5100/health
```

Lưu ý: khi đổi thứ tự 8 lớp trong `server/api_server.py`, app cũ trên điện thoại người dùng sẽ hiển thị sai. Phải phát hành app mới cùng lúc.

**Landing**: trên máy Windows chạy `sh scripts/build_landing.sh` (Git Bash), rồi chép **chỉ** nội dung `build/landing/` vào thư mục `root` của landing trên máy chủ (scp như bước 5). Không bao giờ chép cả thư mục `landing/` (có ảnh người thật, video, bản nháp).

**App**: tăng số build (bước 13) → build (bước 14) → thử (bước 15) → tải `.aab` lên Play Console.

**Phát APK qua landing**: nút "Tải cho Android" trên landing trỏ tới thư mục Google Drive của công ty. Sau bước 15, đổi tên `app-release.apk` thành `clever-skincare-<phiên bản>.apk` (vd `clever-skincare-1.0.0.apk`), tải lên thư mục đó, xoá hoặc chuyển bản cũ sang thư mục con để người dùng không tải nhầm. Thư mục phải chia sẻ "Bất kỳ ai có đường liên kết", quyền Người xem. Chỉ tải APK lên **sau khi** `/health` trên tên miền đã chạy (Phần 1).

---

## Sự cố thường gặp

| Hiện tượng | Nguyên nhân / cách xử lý |
|---|---|
| `pip install` báo hết dung lượng | Thiếu ổ đĩa; thêm `--no-cache-dir`, hoặc xin thêm ổ |
| Server tắt ngay, log có `Killed` | Thiếu RAM khi nạp 4 mô hình: xem "Chạy ít mô hình hơn" |
| Log báo `FileNotFoundError: models/...pt` | Thiếu tệp mô hình hoặc sai quyền: làm lại bước 5, `ls -lh models/` |
| `/health` có `"database": "unavailable"` | Sai `DATABASE_URL` hoặc PostgreSQL chưa chạy: `sudo systemctl status postgresql`, `sudo cat /etc/clever-skincare/api.env` |
| `ImportError: libGL.so.1` | Chưa cài `libgl1`: làm lại bước 2 |
| `curl https://.../health` trả trang HTML của landing | Caddy chưa nạp cấu hình mới hoặc sai khối: kiểm tra bước 9, `sudo journalctl -u caddy -n 50` |
| `502 Bad Gateway` | Server Python chưa chạy hoặc đang nạp mô hình: đợi 1 phút, `sudo systemctl status clever-skincare-api` |
| App báo hết thời gian chờ | Máy chủ chậm (app chờ tối đa 60 giây): xem CPU bằng `top`, cân nhắc giảm số mô hình |
| Build báo `Keystore file ... not found` | Sai đường dẫn `storeFile` trong `key.properties` |
| Cài APK báo "xung đột gói" | Gỡ bản cũ trên điện thoại (khác khoá ký) rồi cài lại |

### Chạy ít mô hình hơn

Nếu máy chủ không đủ RAM/CPU cho 4 mô hình, thêm vào `/etc/clever-skincare/api.env`:

```
MODEL_PATH=models/best.pt,models/best_p2.pt
```

rồi `sudo systemctl restart clever-skincare-api`. Hai mô hình này dùng khoảng 1 GB RAM, nhanh gấp ~2 lần nhưng bắt được ít vùng hơn.

## Bảo mật cần nhớ

- Không bao giờ commit hoặc gửi qua chat: `key.properties`, `*.jks`, `/etc/clever-skincare/api.env`, mật khẩu cơ sở dữ liệu.
- `/analyze` chưa có giới hạn số lần gọi: ai biết địa chỉ đều gọi được. Trước khi quảng bá rộng nên thêm giới hạn tần suất (rate limit) ở Caddy hoặc trong server.
- Chưa có chức năng quên mật khẩu qua email (T-28, cần SMTP công ty).
