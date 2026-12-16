# Việc cần làm — Clever Skincare

Đối chiếu với bộ quy chuẩn Android (`K:\DACS\App\Android\MASTER_PROMPT.md`). Trạng thái: TODO / IN_PROGRESS / BLOCKED / DONE (đã kiểm chứng).

## Đã xong

| ID | Việc | Bằng chứng |
|---|---|---|
| T-01 | App Flutter: đồng ý dữ liệu, phân tích, kết quả, lịch sử, xoá dữ liệu | `flutter test` 18/18, CI xanh |
| T-02 | applicationId `vn.iclever.skinai`, tên "Clever Skincare" | `aapt2` đọc đúng package, PR #2, #4 |
| T-03 | Server Flask: kiểm tra đầu vào, 400/413/500, không lộ lỗi | `pytest` 9/9 |
| T-04 | Mô hình YOLO26x (`model-v2`) qua GitHub Release, có SHA256 | `/analyze` chạy thật trên ảnh tập test, PR #5 |
| T-05 | Lưu ảnh kết quả vào thư viện ảnh / tải xuống trên web | widget test, `flutter build apk --release` thành công, PR #5 |
| T-06 | Landing + chính sách quyền riêng tư | `landing/`, PR #4, #5 |
| T-07 | CI GitHub Actions | PR #1–#5 xanh |

## Còn lại

| ID | Việc | Trạng thái | Ghi chú |
|---|---|---|---|
| T-10 | Thử nút "Lưu ảnh" trên điện thoại Android thật (Android 10 trở xuống và 13+) | TODO | Chưa chạy trên thiết bị |
| T-11 | App icon riêng (adaptive + themed + icon Play 512×512) | TODO | Đang dùng icon mặc định của Flutter. Theo `ICON_MASTER_PROMPT.md` mục I05, cần duyệt concept |
| T-12 | Điều chỉnh ngưỡng nhận diện (`conf`) theo đo đạc precision/recall | TODO (tạm dừng) | Hiện `conf=0.25`; đo trên ~100 ảnh để máy không quá tải |
| T-13 | Upload keystore + `key.properties` | BLOCKED | Chủ dự án tạo và giữ mật khẩu |
| T-14 | Server production có HTTPS + domain API | BLOCKED | Cần chọn nơi chạy và chi phí |
| T-15 | Tài khoản Google Play Console (tổ chức iClever) | BLOCKED | Công ty đăng ký, cần D-U-N-S |
| T-16 | Store listing, Data safety, khai báo app sức khoẻ, xếp loại nội dung | TODO | Xem `MASTER_PROMPT.md` mục 16 |
| T-17 | Danh mục sản phẩm thật thay cho dữ liệu mẫu | BLOCKED | Công ty cung cấp |
| T-18 | Rà soát pháp lý chính sách quyền riêng tư, nội dung tư vấn da | BLOCKED | Pháp chế / bác sĩ da liễu |
| T-19 | DNS `clever-skincare.iclever.vn` cho landing | BLOCKED | Quản trị domain công ty |
| T-20 | `docs/ARCHITECTURE.md`, `docs/SECURITY.md`, `docs/TEST_PLAN.md`, `docs/CHANGELOG.md` | TODO | Bộ quy chuẩn yêu cầu; viết khi có nội dung thật |
| T-21 | Kiểm thử trên thiết bị thật trước phát hành (luồng chính, từ chối quyền, mất mạng) | TODO | |
