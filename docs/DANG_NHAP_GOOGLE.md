# Bật đăng nhập bằng Google

App có hai cách đăng nhập: **email + mật khẩu** và **Google**.

**Trạng thái (17/12/2026):** đã tạo project `clever-skincare` và client Web `939603821185-0llv2uesmkqrt46m4gge0evn6njvj3v7.apps.googleusercontent.com` (không phải bí mật; đã đặt làm mặc định trong `mobile/lib/app_config.dart` và trong `GOOGLE_CLIENT_IDS` trên máy chủ). Client secret không dùng đến (app và server không cần); chủ dự án chọn giữ bản hiện tại, muốn đổi thì Clients → Add secret → xoá bản cũ. Đã có client Android, đã Publish (In production; branding chưa xác minh, không chặn đăng nhập). Caddy đã chuyển `/auth/*`. Còn: thử trên điện thoại thật.

Các bước dưới là cách làm lại từ đầu (ví dụ khi đổi project).

Cách hoạt động: app mở hộp chọn tài khoản Google của Android → Google trả về một **ID token** đã ký → app gửi token lên `POST /auth/google` → máy chủ kiểm tra chữ ký với Google, rồi:

- tài khoản Google đã đăng nhập trước đây → vào đúng tài khoản đó;
- email Google trùng tài khoản đã đăng ký bằng mật khẩu → **gộp** vào tài khoản đó (lịch sử giữ nguyên, sau này đăng nhập cách nào cũng được);
- chưa có → tạo tài khoản mới, chưa có mật khẩu. Người dùng có thể "Đặt mật khẩu" ở tab Tài khoản để đăng nhập thêm bằng email.

App không nhận mật khẩu Google, chỉ nhận email, tên, mã tài khoản Google.

## 1. Google Cloud Console (dùng tài khoản Google của công ty)

Vào https://console.cloud.google.com/:

1. Tạo project, ví dụ `clever-skincare`.
2. **APIs & Services → OAuth consent screen** (Google Auth Platform → Branding):
   - Loại người dùng: **External**.
   - Tên ứng dụng: `Clever Skincare`; email hỗ trợ: email công ty; logo: `mobile/assets/icon/app_icon.png`.
   - Trang chủ: `https://clever-skincare.iclever.vn/`; chính sách quyền riêng tư: `https://clever-skincare.iclever.vn/privacy.html`.
   - Phạm vi (scopes): chỉ `openid`, `email`, `profile` (không cần xét duyệt).
   - Bấm **Publish app** (chuyển từ Testing sang In production). Khi còn Testing, chỉ email trong danh sách "Test users" đăng nhập được.
3. **Clients → Create client → Web application**, tên `Clever Skincare server`. Không cần điền URL. Chép **Client ID** (dạng `xxxx.apps.googleusercontent.com`): đây là `GOOGLE_SERVER_CLIENT_ID`.
4. **Create client → Android**:
   - Package name: `vn.iclever.skinai`
   - SHA-1 của khoá ký (`D:\keys\skinai-upload.jks`):
     ```
     8F:FB:D4:3D:17:7F:E9:F1:98:EA:B0:7A:CA:7E:7A:52:0F:7F:3D:59
     ```
     (xem lại: `keytool -list -v -keystore D:\keys\skinai-upload.jks -alias upload`)
   - Khi lên Google Play có bật Play App Signing: tạo thêm một client Android nữa với SHA-1 trong Play Console → Setup → App signing ("App signing key certificate"), nếu không bản tải từ Play sẽ báo lỗi cấu hình.
   - Client Android không cần chép ID đi đâu; Google nhận diện app qua package + SHA-1.
5. (Chỉ khi làm iOS) **Create client → iOS**, bundle ID `vn.iclever.skinai`. Chép Client ID (`GOOGLE_IOS_CLIENT_ID`) và "iOS URL scheme"; thêm URL scheme đó vào `mobile/ios/Runner/Info.plist` (`CFBundleURLTypes`).

Client ID không phải bí mật (nằm trong app), nhưng **không tạo và không cần "client secret"**.

## 2. Máy chủ

Trên container (`ssh -p 2216 duongnm@100.92.227.67`):

```
cd ~/clever-skincare && git pull
server/.venv/bin/pip install -r server/requirements.txt          # thêm google-auth
echo 'GOOGLE_CLIENT_IDS=<WEB_CLIENT_ID>' >> ~/.config/clever-skincare/api.env
bash server/deploy/run_container.sh stop && bash server/deploy/run_container.sh start
```

Có client iOS thì nối thêm vào cùng dòng, cách nhau dấu phẩy: `GOOGLE_CLIENT_IDS=<WEB_CLIENT_ID>,<IOS_CLIENT_ID>`.

Caddy phải chuyển `/auth/*` vào server (cùng chỗ với `/health`, `/analyze`), nếu không app báo lỗi khi đăng nhập (cả email lẫn Google).

Kiểm tra: `curl -s -X POST https://clever-skincare.iclever.vn/auth/google -H 'Content-Type: application/json' -d '{"id_token":"x"}'` phải trả `invalid_google_token` (401). Nếu trả `google_disabled` (503) là chưa đặt `GOOGLE_CLIENT_IDS`.

## 3. Build app

```
flutter build apk --release --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
```

Client ID Web đã là mặc định trong code nên không cần truyền thêm. Đổi client: `--dart-define=GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>`; ẩn nút Google: `--dart-define=GOOGLE_SERVER_CLIENT_ID=`.

## Lỗi thường gặp

| App báo | Nguyên nhân |
|---|---|
| "Đăng nhập Google chưa được cấu hình đúng" | Thiếu client Android, sai package hoặc SHA-1 (bản tải từ Play dùng SHA-1 của Play App Signing), hoặc `GOOGLE_SERVER_CLIENT_ID` không phải client loại Web |
| "Không xác minh được tài khoản Google" | `GOOGLE_CLIENT_IDS` trên máy chủ khác `GOOGLE_SERVER_CLIENT_ID` lúc build |
| "Đăng nhập bằng Google chưa được bật" | Máy chủ chưa có `GOOGLE_CLIENT_IDS` |
| Chỉ vài người đăng nhập được | OAuth consent screen còn ở chế độ Testing |
| "Máy này chưa có tài khoản Google..." | Điện thoại không có Google Play Services / chưa thêm tài khoản Google |
