# Clever Skincare

Ứng dụng di động phân tích da bằng AI của **Công ty Cổ phần iClever** (thương hiệu CleverLab) (`vn.iclever.skinai`): người dùng chụp ảnh khuôn mặt, máy chủ chạy mô hình YOLO phát hiện 8 loại vấn đề da (da sạm, đồi mồi, lão hóa, lỗ chân lông to, mao mạch, mụn trứng cá, nám, tàn nhang), ứng dụng hiển thị kết quả, gợi ý chăm sóc và theo dõi thay đổi theo thời gian.

> Kết quả chỉ mang tính tham khảo, không phải chẩn đoán y khoa.

## Cấu trúc

```
mobile/   Ứng dụng Flutter (Android, iOS)
server/   API Flask chạy mô hình YOLO
landing/  Landing page tĩnh cho clever-skincare.iclever.vn
docs/     Hướng dẫn phát hành, demo
```

## Chạy thử trên máy

Hướng dẫn đầy đủ (Chrome, máy ảo, điện thoại thật qua Wi-Fi, kịch bản demo, gỡ lỗi): [docs/DEMO_LOCAL.md](docs/DEMO_LOCAL.md). Tóm tắt:

**Máy chủ** (Python 3.10+):

```bash
cd server
pip install -r requirements.txt
./scripts/download_model.sh      # cần `gh auth login`
python api_server.py             # http://localhost:5000
```

**Ứng dụng** (Flutter 3.38):

```bash
cd mobile
flutter pub get
flutter run                      # máy ảo Android tự trỏ tới http://10.0.2.2:5000
flutter run --dart-define=API_BASE_URL=https://xxxx.ngrok-free.app   # điện thoại thật
```

## Kiểm thử

```bash
cd mobile && flutter analyze && flutter test
cd server && pip install -r requirements-test.txt && pytest
```

CI (GitHub Actions) chạy các lệnh trên cho mọi pull request và mọi commit vào `main`.

## Mô hình

Trọng số (`best.pt`, ~114MB) không nằm trong git mà được đính kèm vào [GitHub Release](../../releases) với tag `model-vN`. Khi huấn luyện lại mô hình, tạo release mới `model-v2`, `model-v3`... kèm tệp `best.pt.sha256`, không ghi đè bản cũ.

Thứ tự lớp trong `server/api_server.py` (`CLASSES`) phải khớp với `mobile/lib/models/skin_condition.dart`.

## Quy trình làm việc

- `main` luôn ở trạng thái build được. Mọi thay đổi đi qua nhánh riêng (`feature/...`, `fix/...`) và pull request, CI phải xanh trước khi merge.
- Phát hành ứng dụng: gắn tag `app-v1.0.0`, tăng `version` trong `mobile/pubspec.yaml`.
- Không commit khoá ký, mật khẩu, `.env`. Xem `.gitignore`.

Hướng dẫn phát hành lên Google Play / App Store và triển khai máy chủ: [docs/PHAT_HANH.md](docs/PHAT_HANH.md).
