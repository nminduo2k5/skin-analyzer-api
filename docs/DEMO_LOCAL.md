# Chạy demo Clever Skincare trên máy local

Hướng dẫn này dành cho máy Windows. Chạy demo cần hai phần chạy cùng lúc:

1. **Máy chủ AI** (`server/`): nhận ảnh và trả kết quả phân tích.
2. **Ứng dụng** (`mobile/`): chạy trên Chrome, máy ảo Android hoặc điện thoại thật.

## 1. Cài đặt một lần

| Công cụ | Phiên bản | Kiểm tra |
|---|---|---|
| Flutter SDK | 3.38.5 | `flutter --version` |
| Python | 3.10 – 3.12 | `python --version` |
| GitHub CLI (để tải mô hình) | bất kỳ | `gh auth status` |
| JDK 17 (chỉ khi build cho Android) | 17 | `java -version` |

Flutter chỉ chạy được bằng lệnh `flutter` sau khi đã thêm thư mục `...\flutter\bin` vào biến môi trường **Path** rồi mở lại terminal.

### Máy chủ

```bat
cd /d <thư-mục-repo>\server
python -m venv .venv
.venv\Scripts\activate
pip install torch --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt
```

Bước cài `torch` bản CPU riêng giúp tránh tải bản GPU nặng vài GB.

Tải tệp mô hình `best.pt` (~113MB) từ GitHub Release về `server\models\`:

```bat
gh release download model-v2 --repo nminduo2k5/skin-analyzer-api --pattern best.pt --dir models
```

Nếu máy đã có sẵn tệp `best.pt`, có thể bỏ qua bước tải và trỏ tới tệp đó bằng biến `MODEL_PATH` (xem mục 2).

### Ứng dụng

```bat
cd /d <thư-mục-repo>\mobile
flutter pub get
```

## 2. Bật máy chủ AI

Mở **cửa sổ terminal thứ nhất**:

```bat
cd /d <thư-mục-repo>\server
.venv\Scripts\activate
set CORS_ORIGINS=http://localhost:8090
python api_server.py
```

- Đợi đến khi thấy dòng `Running on http://127.0.0.1:5000`.
- Kiểm tra bằng cách mở http://localhost:5000/health trên trình duyệt; kết quả phải là `{"status":"ok"}`.
- Nếu mô hình không nằm ở `models\best.pt`, đặt thêm biến trước khi chạy: `set MODEL_PATH=D:\duong\dan\best.pt`.
- Lần đầu chạy, Windows có thể hỏi về tường lửa. Chọn **Allow** (cho mạng Private) nếu cần demo trên điện thoại thật.

## 3. Mở ứng dụng

Mở **cửa sổ terminal thứ hai** và chọn một trong ba cách dưới đây.

### Cách A: Chrome (nhanh nhất, không cần điện thoại)

```bat
cd /d <thư-mục-repo>\mobile
flutter run -d chrome --web-port 8090
```

Chrome sẽ tự mở ứng dụng. Cổng `8090` phải trùng với `CORS_ORIGINS` đã đặt ở bước 2.

Lưu ý khi chạy trên Chrome:

- Nút "Chụp ảnh" mở hộp thoại chọn tệp vì Chrome không mở camera; hãy chọn một ảnh khuôn mặt có sẵn.
- Lịch sử chỉ giữ trong bộ nhớ và sẽ mất khi tải lại trang.

### Cách B: Máy ảo Android

Mở máy ảo trong Android Studio (Device Manager), sau đó chạy:

```bat
flutter run
```

Máy ảo tự kết nối tới máy chủ trên máy tính qua địa chỉ `http://10.0.2.2:5000`, không cần cấu hình thêm.

### Cách C: Điện thoại Android thật (cùng mạng Wi-Fi với máy tính)

1. Lấy địa chỉ IP của máy tính: chạy `ipconfig` và xem dòng **IPv4 Address** của Wi-Fi, ví dụ `192.168.1.25`.
2. Trên điện thoại, mở trình duyệt và vào `http://192.168.1.25:5000/health`. Nếu thấy `{"status":"ok"}` thì điện thoại đã kết nối được tới máy chủ.
3. Bật **USB debugging** trên điện thoại (Cài đặt → Thông tin điện thoại → chạm 7 lần vào "Số hiệu bản tạo" → Tùy chọn nhà phát triển), rồi cắm cáp và chạy:

   ```bat
   flutter run --dart-define=API_BASE_URL=http://192.168.1.25:5000
   ```

   Nếu muốn có tệp APK để gửi cho người khác cài thử (mọi người phải dùng cùng mạng Wi-Fi):

   ```bat
   flutter build apk --debug --dart-define=API_BASE_URL=http://192.168.1.25:5000
   ```

   Tệp APK được tạo tại `build\app\outputs\flutter-apk\app-debug.apk`.

Chỉ bản **debug** được phép gọi máy chủ qua `http://`. Bản release bắt buộc dùng `https://` (xem [PHAT_HANH.md](PHAT_HANH.md)).

## 4. Kịch bản demo gợi ý

1. **Màn hình chào mừng**: tích ô đồng ý rồi bấm **Bắt đầu**.
2. **Trang chủ**: bấm **Phân tích da AI**, chọn ảnh, rồi bấm **Phân tích ngay**. Mỗi lần phân tích mất vài giây.
3. **Kết quả**: xem điểm da, các vùng được đánh dấu (có thể chuyển qua lại giữa ảnh đã đánh dấu và ảnh gốc), bấm từng vấn đề để xem gợi ý chăm sóc.
4. Phân tích thêm một ảnh khác, sau đó mở tab **Lịch sử** để xem biểu đồ xu hướng và phần so sánh với lần trước.
5. Mở tab **Sản phẩm**: các sản phẩm phù hợp với kết quả vừa phân tích được đưa lên đầu.
6. Vào **Tài khoản → Thông tin cá nhân**, nhập tên: lời chào ở Trang chủ đổi theo tên vừa nhập.

## 5. Gỡ lỗi thường gặp

| Hiện tượng | Nguyên nhân / cách xử lý |
|---|---|
| `'flutter' is not recognized` | Chưa thêm `...\flutter\bin` vào Path, hoặc chưa mở lại terminal sau khi thêm. |
| App báo "Không kết nối được máy chủ" | Máy chủ chưa chạy, hoặc sai địa chỉ. Kiểm tra lại `/health` trên đúng thiết bị đang chạy app. |
| Chrome báo lỗi kết nối, còn `/health` vẫn chạy được | Chưa đặt `CORS_ORIGINS`, hoặc cổng không trùng với `--web-port`. |
| Điện thoại không vào được `/health` | Tường lửa Windows đang chặn cổng 5000, hoặc điện thoại và máy tính không cùng mạng Wi-Fi. |
| `ModuleNotFoundError` khi chạy máy chủ | Chưa kích hoạt venv (`.venv\Scripts\activate`) hoặc chưa chạy `pip install`. |
| Không tìm thấy `models/best.pt` | Chạy bước tải mô hình ở mục 1 hoặc đặt biến `MODEL_PATH`. |
| Build Android báo `JAVA_HOME is not set` | Cài JDK 17 và đặt biến `JAVA_HOME`. |
| Cổng 5000 hoặc 8090 đã bị chiếm | Đổi sang cổng khác: `set PORT=5001` cho máy chủ, và `--web-port`/`CORS_ORIGINS`/`API_BASE_URL` tương ứng cho app. |

Để tắt demo: bấm `q` trong cửa sổ Flutter và `Ctrl+C` trong cửa sổ máy chủ.
