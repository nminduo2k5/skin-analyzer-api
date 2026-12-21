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
flutter run --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn   # điện thoại thật, máy chủ công ty
```

## Tài khoản và lịch sử

Đăng nhập là không bắt buộc. Người dùng đăng nhập (email + mật khẩu) thì hồ sơ và kết quả phân tích được sao lưu, đồng bộ giữa các máy; **ảnh không bao giờ được tải lên**, chỉ nằm trên máy đã chụp. Server: `server/accounts.py` (PostgreSQL qua `DATABASE_URL`, mặc định SQLite khi chạy thử), danh sách API ở đầu tệp. App: `mobile/lib/services/account_service.dart`, màn hình `auth_screen.dart`.

## Kiểm thử

```bash
cd mobile && flutter analyze && flutter test
cd server && pip install -r requirements-test.txt && pytest
```

CI (GitHub Actions) chạy các lệnh trên cho mọi pull request và mọi commit vào `main`.

## Mô hình

Trọng số (`best.pt`, ~113MB) không nằm trong git mà được đính kèm vào [GitHub Release](../../releases) với tag `model-vN`. Khi huấn luyện lại mô hình, tạo release mới (`model-v3`, `model-v4`...) kèm tệp `best.pt.sha256`, không ghi đè bản cũ.

| Tag | Kiến trúc | Huấn luyện | Tập kiểm định (P / R / mAP50 / mAP50-95) |
|---|---|---|---|
| `best_p2.pt` (chưa có release) | YOLO26x-P2, 57,8 triệu tham số, 2 lớp | 640px, 110 epoch, ultralytics 8.4.4 | 0,823 / 0,774 / 0,822 / 0,617 (2 lớp) |
| `yolo11x.pt` (chưa có release) | YOLO11x, 8 lớp | 640px, 110 epoch | 0,847 / 0,792 / 0,843 / 0,677 |
| `rtdetr_l.pt` (chưa có release) | RT-DETR-L, 8 lớp (`last.pt`, epoch 109) | 640px | 0,795 / 0,796 / 0,811 / 0,537 |
| `model-v2` (`best.pt`) | YOLO26x, 58,8 triệu tham số | 640px, 110 epoch, ultralytics 8.4.4 | 0,839 / 0,790 / 0,845 / 0,630 |
| `model-v1` | YOLO11x, 56,9 triệu tham số | 640px, 100 epoch | — |

`model-v2` chạy được với `ultralytics==8.3.241` đang ghim trong `server/requirements.txt` (đã thử trên ảnh tập test).

Server chạy mọi mô hình trong `MODEL_PATH` (mặc định cả 4 tệp ở bảng trên), nhận lớp theo **tên**, rồi gộp các khung cùng loại trùng vùng (IoU ≥ `MERGE_IOU` hoặc nằm trong nhau ≥ `MERGE_CONTAIN`), giữ khung tin cậy nhất. Danh sách `CLASSES` trong `server/api_server.py` phải khớp thứ tự với `mobile/lib/models/skin_condition.dart`.

## Quy trình làm việc

- `main` luôn ở trạng thái build được. Mọi thay đổi đi qua nhánh riêng (`feature/...`, `fix/...`) và pull request, CI phải xanh trước khi merge.
- Phát hành ứng dụng: gắn tag `app-v1.0.0`, tăng `version` trong `mobile/pubspec.yaml`.
- Không commit khoá ký, mật khẩu, `.env`. Xem `.gitignore`.

Hướng dẫn phát hành lên Google Play / App Store và triển khai máy chủ: [docs/PHAT_HANH.md](docs/PHAT_HANH.md).
Triển khai từng bước lên máy chủ công ty và đóng gói app: [docs/TRIEN_KHAI_A_Z.md](docs/TRIEN_KHAI_A_Z.md).
