# Phát hành Clever Skincare

Các lệnh `flutter` chạy trong thư mục `mobile/`, các lệnh máy chủ chạy trong `server/`.

## 1. Việc bắt buộc trước khi lên store

| # | Việc | Ở đâu |
|---|------|-------|
| 1 | ~~Mã định danh app~~ — đã đặt `vn.iclever.skinai` cho Android và iOS. **Không được đổi sau khi phát hành.** Trên iOS cần đăng ký App ID này trong tài khoản Apple Developer của công ty rồi chọn Team trong Xcode → Runner → Signing. | `mobile/android/app/build.gradle.kts`, Xcode |
| 2 | Đăng ký tài khoản nhà phát triển đứng tên Công ty Cổ phần iClever: Google Play Console (tài khoản tổ chức, cần mã số D-U-N-S) và Apple Developer Program (tổ chức, cần D-U-N-S) | play.google.com/console, developer.apple.com |
| 3 | Thay danh mục sản phẩm mẫu bằng sản phẩm thật, đã có quyền dùng tên thương hiệu | `mobile/lib/data/product_catalog.dart` |
| 4 | Nhờ người có chuyên môn da liễu duyệt nội dung gợi ý | `mobile/lib/models/skin_condition.dart` |
| 5 | Nhờ pháp chế duyệt nội dung quyền riêng tư, thêm thông tin liên hệ, đăng chính sách lên một URL công khai (cả hai store đều yêu cầu), ví dụ trên landing page `skin-ai.iclever.vn` theo cách đặt tên các sản phẩm khác của công ty | `mobile/lib/screens/info_screens.dart` |
| 6 | Thay icon và splash mặc định của Flutter | `mobile/android/app/src/main/res/mipmap-*`, `mobile/ios/Runner/Assets.xcassets` |
| 7 | Triển khai máy chủ API có HTTPS (mục 3) | `server/` |

## 2. Build ứng dụng

URL máy chủ được truyền lúc build, không sửa trong code. Nếu bản release không có URL, app sẽ báo "chưa được cấu hình" chứ không gọi về máy lập trình viên.

```bash
# Chạy thử (máy ảo Android tự trỏ tới http://10.0.2.2:5000)
flutter run

# Chạy thử trên điện thoại thật qua ngrok
flutter run --dart-define=API_BASE_URL=https://xxxx.ngrok-free.app

# Bản phát hành Google Play
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.tencongty.vn

# Bản phát hành iOS (cần máy Mac)
flutter build ipa --release --dart-define=API_BASE_URL=https://api.tencongty.vn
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
- Biến môi trường: `MODEL_PATH`, `MAX_UPLOAD_MB` (mặc định 10), `CORS_ORIGINS` (chỉ cần khi chạy bản web).
- Hiện API **chưa có xác thực**: ai biết URL cũng gọi được. Trước khi mở rộng quy mô nên thêm API key hoặc giới hạn tần suất gọi.

## 4. Khai báo trên store

- **Data safety (Google Play) / App Privacy (Apple):** ảnh được gửi lên máy chủ để xử lý, không lưu trên máy chủ, không chia sẻ cho bên thứ ba. Hồ sơ và lịch sử chỉ lưu trên thiết bị.
- **Danh mục:** Sức khoẻ & thể hình hoặc Làm đẹp. Không quảng cáo là công cụ chẩn đoán y khoa. App đã có ghi chú miễn trừ ở màn hình chào mừng và ở mọi màn hình kết quả.

## 5. Landing page

Thư mục `landing/` là trang tĩnh (HTML + CSS, không cần build) cho `https://clever-skincare.iclever.vn/`:

- `index.html`: giới thiệu sản phẩm. Khi app lên store, thay hai ô "Sắp có trên" bằng link tới Google Play và App Store.
- `privacy.html`: chính sách quyền riêng tư. Đây là link dùng để khai báo trên hai store. Pháp chế cần duyệt trước khi công bố, đặc biệt các cam kết "không lưu ảnh", "không dùng ảnh để huấn luyện", độ tuổi tối thiểu 13.

Đưa lên mạng: tạo bản ghi DNS `clever-skincare` trong tên miền `iclever.vn` (đang dùng Cloudflare), rồi chép thư mục `landing/` lên máy chủ web đang phục vụ các trang sản phẩm khác, hoặc dùng Cloudflare Pages với thư mục gốc là `landing`.
