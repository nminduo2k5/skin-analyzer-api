# Phát hành Clever Skincare

Các bước cụ thể từng lệnh (đưa server lên máy chủ công ty, Caddy, PostgreSQL, đóng gói app): xem [TRIEN_KHAI_A_Z.md](TRIEN_KHAI_A_Z.md).

Các lệnh `flutter` chạy trong thư mục `mobile/`, các lệnh máy chủ chạy trong `server/`.

## 1. Việc bắt buộc trước khi lên store

| # | Việc | Ở đâu |
|---|------|-------|
| 1 | ~~Mã định danh app~~ — đã đặt `vn.iclever.skinai` cho Android và iOS. **Không được đổi sau khi phát hành.** Trên iOS cần đăng ký App ID này trong tài khoản Apple Developer của công ty rồi chọn Team trong Xcode → Runner → Signing. | `mobile/android/app/build.gradle.kts`, Xcode |
| 2 | Đăng ký tài khoản nhà phát triển đứng tên Công ty Cổ phần iClever: Google Play Console (tài khoản tổ chức, cần mã số D-U-N-S) và Apple Developer Program (tổ chức, cần D-U-N-S) | play.google.com/console, developer.apple.com |
| 3 | Thay danh mục sản phẩm mẫu bằng sản phẩm thật, đã có quyền dùng tên thương hiệu | `mobile/lib/data/product_catalog.dart` |
| 4 | Nhờ người có chuyên môn da liễu duyệt nội dung gợi ý | `mobile/lib/models/skin_condition.dart` |
| 5 | Nhờ pháp chế duyệt nội dung quyền riêng tư, thêm thông tin liên hệ, đăng chính sách lên một URL công khai (cả hai store đều yêu cầu), tại `https://clever-skincare.iclever.vn/privacy.html` | `mobile/lib/screens/info_screens.dart` |
| 6 | Thay icon và splash mặc định của Flutter | `mobile/android/app/src/main/res/mipmap-*`, `mobile/ios/Runner/Assets.xcassets` |
| 7 | Triển khai máy chủ API có HTTPS (mục 3) | `server/` |

## 2. Build ứng dụng

URL máy chủ truyền lúc build bằng `--dart-define=API_BASE_URL=...`. Bản release không truyền thì dùng mặc định `https://clever-skincare.iclever.vn` (`AppConfig.productionApiBaseUrl`); không bao giờ gọi về máy lập trình viên.

```bash
# Chạy thử (máy ảo Android tự trỏ tới http://10.0.2.2:5000)
flutter run

# Chạy thử trên điện thoại thật, dùng máy chủ công ty
flutter run --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn

# Bản phát hành Google Play
flutter build appbundle --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn

# Bản phát hành iOS (cần máy Mac)
flutter build ipa --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
```

Mỗi lần nộp lên store phải tăng số build sau dấu `+` trong `mobile/pubspec.yaml` (`version: 1.0.0+1`).

### Khoá ký Android (làm một lần, cất giữ cẩn thận)

```bash
keytool -genkey -v -keystore skinai-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Tạo `mobile/android/key.properties` (đã có trong .gitignore, **không commit**):

```
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/duong/dan/skinai-upload.jks
```

Nếu không có tệp này, bản release sẽ được ký bằng khoá debug: vẫn cài thử được nhưng Google Play sẽ từ chối.

## 3. Máy chủ API

```bash
cd server
pip install -r requirements.txt
./scripts/download_model.sh          # tải models/best.pt từ GitHub Release
gunicorn -w 1 --threads 2 --timeout 120 -b 0.0.0.0:5000 api_server:app
```

- Cần đặt sau HTTPS (Nginx, Cloudflare, hoặc nền tảng có sẵn TLS như Render/Railway). Bản release Android chặn kết nối http.
- Mô hình (`best.pt`, ~113MB) chạy trên CPU mất vài giây mỗi ảnh. Nên chọn máy có ít nhất 2GB RAM. Mỗi worker nạp một bản mô hình nên để `-w 1`, cần thêm thì tăng `--threads` hoặc thêm máy.
- Biến môi trường: `MODEL_PATH`, `MAX_UPLOAD_MB` (mặc định 10), `CORS_ORIGINS` (chỉ cần khi chạy bản web), `DATABASE_URL` (bắt buộc ở production, xem dưới).
- `/analyze` hiện **chưa có xác thực**: ai biết URL cũng gọi được. Trước khi mở rộng quy mô nên thêm API key hoặc giới hạn tần suất gọi.

### Cơ sở dữ liệu tài khoản (PostgreSQL)

Tài khoản (không bắt buộc với người dùng) và lịch sử đã sao lưu nằm trong PostgreSQL trên máy chủ API. Máy chủ chỉ lưu email, mật khẩu đã băm, hồ sơ và kết quả phân tích; **không lưu ảnh**. Các bảng tự được tạo khi server khởi động (`server/accounts.py`).

```bash
sudo apt install postgresql
sudo -u postgres createuser --pwprompt clever        # đặt mật khẩu mạnh
sudo -u postgres createdb -O clever clever_skincare
export DATABASE_URL='postgresql+psycopg://clever:MAT_KHAU@127.0.0.1:5432/clever_skincare'
```

- Đặt `DATABASE_URL` trong file môi trường của service (systemd `EnvironmentFile`), không commit. Không mở cổng 5432 ra Internet.
- Sao lưu hằng ngày, giữ 30 ngày (khớp cam kết ở trang `xoa-tai-khoan.html`), ví dụ cron: `pg_dump -Fc clever_skincare > /backup/clever_$(date +%F).dump` rồi xoá bản cũ hơn 30 ngày (`find /backup -name 'clever_*.dump' -mtime +30 -delete`).
- `/health` có trường `database`: `ok` / `unavailable`. Cơ sở dữ liệu lỗi thì chỉ các API tài khoản trả 503, `/analyze` vẫn chạy.
- Khoá đăng nhập sau 5 lần sai tính theo email, lưu trong bộ nhớ của tiến trình: giữ `-w 1` (đã như vậy vì mô hình).
- Chưa có quên mật khẩu qua email (cần máy chủ gửi mail). Trong lúc chờ, hỗ trợ viên xoá tài khoản theo yêu cầu bằng SQL: `DELETE FROM analyses WHERE user_id=…; DELETE FROM sessions WHERE user_id=…; DELETE FROM users WHERE id=…;`.

## 4. Khai báo trên store

- **Data safety (Google Play) / App Privacy (Apple):** ảnh được gửi lên máy chủ để xử lý, không lưu trên máy chủ, không chia sẻ cho bên thứ ba. Khi người dùng tạo tài khoản (không bắt buộc): thu thập email (quản lý tài khoản), tên/năm sinh/loại da và kết quả phân tích (chức năng ứng dụng), mã hoá khi truyền, người dùng yêu cầu xoá được. Không dùng cho quảng cáo, không chia sẻ.
- **Xoá tài khoản:** Google Play yêu cầu một URL web hướng dẫn xoá tài khoản: `https://clever-skincare.iclever.vn/xoa-tai-khoan.html`. App Store yêu cầu xoá được ngay trong app: đã có (Tài khoản → Xoá tài khoản).
- **Danh mục:** Sức khoẻ & thể hình hoặc Làm đẹp. Không quảng cáo là công cụ chẩn đoán y khoa. App đã có ghi chú miễn trừ ở màn hình chào mừng và ở mọi màn hình kết quả.

## 5. Landing page

Thư mục `landing/` là trang tĩnh (HTML + CSS, không cần build) cho `https://clever-skincare.iclever.vn/`:

- `index.html`: giới thiệu sản phẩm. Nút "Tải cho Android" trỏ tới thư mục Google Drive chứa tệp APK (thư mục phải chia sẻ "Bất kỳ ai có đường liên kết"; chỉ đặt vào đó APK release đã ký, build với địa chỉ máy chủ công ty). Khi app lên store, thay nút này và ô "Sắp có trên App Store" bằng link store.
- `privacy.html`: chính sách quyền riêng tư. Đây là link dùng để khai báo trên hai store. Pháp chế cần duyệt trước khi công bố, đặc biệt các cam kết "không lưu ảnh", "không dùng ảnh để huấn luyện", độ tuổi tối thiểu 13.

Đang chạy tại `https://clever-skincare.iclever.vn/`: máy chủ công ty `14.225.83.198` (cùng máy với `invoice-scanner.iclever.vn`), web server Caddy tự cấp HTTPS. Bản ghi DNS `clever-skincare` trong Cloudflare để chế độ DNS only, trỏ thẳng về IP này.

Cập nhật landing: chạy `sh scripts/build_landing.sh`, rồi chép **chỉ** nội dung `build/landing/` lên thư mục web của site trên máy chủ (hỏi quản lý đường dẫn và quyền SSH). Script chỉ lấy 4 tệp công khai; ảnh, video, bản nháp khác trong `landing/` không bao giờ được đưa lên.

Header bảo mật nên thêm vào khối site trong Caddyfile:

```
header {
    X-Content-Type-Options nosniff
    X-Frame-Options DENY
    Referrer-Policy strict-origin-when-cross-origin
    Strict-Transport-Security "max-age=31536000"
}
```
