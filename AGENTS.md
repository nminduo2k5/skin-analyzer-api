# AGENTS.md — Clever Skincare

Quy tắc cho mọi AI Agent làm việc trong repo này. Bộ quy chuẩn tổng của công ty:

- Android: `K:\DACS\App\Android\` (`MASTER_PROMPT.md`, `TASK_EXECUTION_WORKFLOW.md`, `UI_UX_MASTER_PROMPT.md`, `ICON_MASTER_PROMPT.md`).
- iOS (tham khảo cho phần App Store): `K:\DACS\App\App\`.

Khi checkout repo ở máy khác không có các thư mục trên, file này vẫn đủ để làm việc.

## Sản phẩm

- Clever Skincare — app phân tích da bằng AI của CleverLab, Công ty Cổ phần iClever (iclever.vn).
- applicationId / bundle ID: `vn.iclever.skinai` (không đổi).
- Landing: `clever-skincare.iclever.vn` (thư mục `landing/`).
- Kết quả AI chỉ mang tính tham khảo, không thay thế chẩn đoán y khoa: giữ nguyên tuyên bố này ở mọi nơi hiển thị kết quả.

## Stack thực tế (khác bộ iOS của công ty)

| Phần | Công nghệ |
|---|---|
| `mobile/` | Flutter 3.38.5 / Dart 3.10, Android + iOS, state bằng ChangeNotifier + InheritedWidget (`AppScope`), SQLite (`sqflite`), ảnh lưu tệp qua `ImageStore` |
| `server/` | Python, Flask + ultralytics (4 mô hình gộp, xem README), gunicorn; tài khoản + lịch sử: SQLAlchemy + PostgreSQL (`accounts.py`, SQLite khi chạy thử) |
| `landing/` | HTML/CSS tĩnh |
| CI | GitHub Actions: format, analyze, test Flutter + pytest |

Không tự đổi stack sang React Native/NestJS.

## Lệnh kiểm tra bắt buộc trước khi báo xong

```bash
cd mobile && dart format lib test && flutter analyze && flutter test
cd server && python -m pytest -q
```

Thay đổi native/plugin: chạy thêm `flutter build apk --release` (cần JDK 17, `JAVA_HOME`).

## Quy tắc riêng của repo

- Thay đổi đi qua nhánh riêng + pull request; CI phải xanh trước khi merge. Không push thẳng `main`.
- Không commit: trọng số mô hình (`*.pt`, `*.onnx`), keystore, `key.properties`, `.env`, ảnh tập dữ liệu (riêng tư).
- Mô hình mới: tạo GitHub Release `model-vN` mới kèm `best.pt.sha256`, không ghi đè bản cũ; thứ tự 8 lớp trong `server/api_server.py` phải khớp `mobile/lib/models/skin_condition.dart`.
- Không dùng ảnh người thật trong tập dữ liệu cho marketing, landing hay ảnh store.
- Thêm quyền Android/iOS mới: cập nhật chính sách quyền riêng tư ở `landing/privacy.html` và màn Quyền riêng tư trong app.
- Máy phát triển cấu hình yếu: tránh chạy đánh giá/huấn luyện nặng khi chưa hỏi chủ dự án.
- Task lớn: theo `TASK_EXECUTION_WORKFLOW.md`, lưu tài liệu task tại `docs/tasks/TASK-xxx-slug/`.
- Cập nhật `docs/TASKS.md` và `docs/PROGRESS.md` sau mỗi việc; chỉ ghi DONE khi đã kiểm chứng.
- Báo cáo bằng tiếng Việt; code, tên file bằng tiếng Anh.
- App có 2 ngôn ngữ (Việt, Anh). Chữ hiển thị trong widget đặt ở `mobile/lib/l10n/app_vi.arb` + `app_en.arb` (cùng khoá), dùng `context.l10n.<khoá>`; dữ liệu tĩnh/dịch vụ không có context dùng `AppLang.t(vi, en)`. Sửa ARB xong chạy `flutter gen-l10n` (build/pub get cũng tự chạy). Test ghim tiếng Việt qua `app_locale`.

## Tài liệu

- `README.md` — cấu trúc, cách chạy.
- `docs/DEMO_LOCAL.md` — chạy demo trên máy.
- `docs/PHAT_HANH.md` — build, ký, phát hành, triển khai server, landing.
- `docs/TASKS.md`, `docs/PROGRESS.md` — việc cần làm và tiến độ.
