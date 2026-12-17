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

| T-08 | Thang điểm mới: không có vấn đề = 100, có vấn đề tối đa 59 | DONE | pytest `test_skin_score`; landing cập nhật số minh họa |
| T-09 | Lời khuyên theo lối sống → chăm sóc → khi nào đi khám → sản phẩm đối tác | DONE | `flutter test` 18/18 |

## Còn lại

| ID | Việc | Trạng thái | Ghi chú |
|---|---|---|---|
| T-10 | Thử nút "Lưu ảnh" trên điện thoại Android thật (Android 10 trở xuống và 13+) | TODO | Chưa chạy trên thiết bị |
| T-11 | App icon riêng (adaptive + themed + icon Play 512×512) | DONE | Từ `mobile/assets/icon/icon_app.png` (chủ dự án chọn), sinh bằng `scripts/gen_icons.py`: Android legacy + adaptive + monochrome, iOS, web, landing, logo trong app. Còn icon Play 512×512 khi lên store |
| T-12 | Ảnh của người dùng không ra kết quả: xoay ảnh theo EXIF, ngưỡng `conf` 0.10 (đổi qua `CONF_THRESHOLD`) | DONE | pytest 17/17; ảnh xoay EXIF: server cũ 0 vùng, server mới 5 vùng (khớp ảnh thẳng) |
| T-13 | Upload keystore + `key.properties` | BLOCKED | Chủ dự án tạo và giữ mật khẩu |
| T-14 | Server production có HTTPS: API chạy chung tên miền `https://clever-skincare.iclever.vn` (Caddy chuyển `/analyze`, `/health`, `/auth/*`, `/me`, `/history` vào gunicorn) | TODO | Theo quyết định của leader. Script `scripts/deploy_server.bat` + `server/deploy/setup_server.sh` (tự làm mọi bước trừ Caddy), các bước: `docs/TRIEN_KHAI_A_Z.md`. Bản mới đã dựng + thử đạt trong container (`~/clever-skincare`, xem PROGRESS 16/12). Đã bật bản mới ở cổng 5000 (16/12). Caddy đã chuyển đủ đường dẫn (17/12). `deploy_server.bat` + `setup_server.sh` dành cho máy có systemd, không dùng cho devbox. Còn: sao lưu DB tự động và tự bật server khi devbox khởi động lại (không có cron/systemd, cần leader) |
| T-15 | Tài khoản Google Play Console (tổ chức iClever) | BLOCKED | Công ty đăng ký, cần D-U-N-S |
| T-16 | Store listing, Data safety, khai báo app sức khoẻ, xếp loại nội dung | TODO | Xem `MASTER_PROMPT.md` mục 16 |
| T-17 | Danh mục sản phẩm của đối tác thật (tên, thương hiệu, giá) thay dữ liệu mẫu trong `mobile/lib/data/product_catalog.dart`, rồi đặt `productCatalogIsSample = false` | BLOCKED | Công ty cung cấp danh sách đối tác đã ký |
| T-18 | Rà soát pháp lý chính sách quyền riêng tư, nội dung tư vấn da | BLOCKED | Pháp chế / bác sĩ da liễu |
| T-19 | DNS `clever-skincare.iclever.vn` cho landing | DONE | Chạy trên `14.225.83.198` (Caddy, HTTPS), nội dung khớp `main`; kiểm tra 16/12/2026 |
| T-20 | `docs/ARCHITECTURE.md`, `docs/SECURITY.md`, `docs/TEST_PLAN.md`, `docs/CHANGELOG.md` | TODO | Bộ quy chuẩn yêu cầu; viết khi có nội dung thật |
| T-22 | Bác sĩ da liễu duyệt nội dung lời khuyên trong `skin_condition.dart` | TODO | Bắt buộc trước khi phát hành |
| T-23 | Đưa `best_p2.pt`, `yolo11x.pt`, `rtdetr_l.pt` lên GitHub Release (`model-v3`, kèm SHA256) và cập nhật `scripts/download_model.sh` tải đủ 4 tệp | TODO | Hiện chỉ có trên máy; server production sẽ thiếu các tệp này |
| T-26 | Cập nhật landing đang chạy lên giao diện mới (PR #7) và thang điểm mới; thêm header bảo mật trong Caddy | TODO | Cần quyền SSH máy chủ landing |
| T-27 | Tài khoản (email + mật khẩu, không bắt buộc) và đồng bộ lịch sử qua PostgreSQL; máy chủ chỉ lưu kết quả, không lưu ảnh | DONE | pytest 44 (24 test tài khoản, chạy cả trên PostgreSQL 18), flutter test 29; trang `xoa-tai-khoan.html` |
| T-28 | Quên mật khẩu qua email | TODO | Cần máy chủ gửi mail (SMTP) của công ty |
| T-29 | Lưu token đăng nhập bằng `flutter_secure_storage` thay `shared_preferences` | TODO | Plugin native: phải build thử APK |
| T-30 | Pháp chế duyệt phần tài khoản trong `privacy.html` và `xoa-tai-khoan.html` (cam kết 7 ngày làm việc, bản sao lưu 30 ngày) | TODO | |
| T-31 | Cài PostgreSQL + cron sao lưu trên máy chủ API | TODO | Chờ T-14 |
| T-25 | Chọn cấu hình server production: 4 mô hình (~10–25 s/ảnh CPU, ~550 MB trọng số) hay ít hơn; cân nhắc máy có GPU | TODO | |
| T-24 | Cải thiện mô hình mụn dày đặc / ảnh chụp nghiêng (thêm dữ liệu, huấn luyện lại) | TODO | Ảnh test 128e2bd4-13: 6 nhãn mụn, cả 2 mô hình chỉ bắt 1–2 ở mọi ngưỡng và imgsz 640/960/1280 |
| T-32 | Giao diện app hướng người dùng nữ, bớt cảm giác "app AI": hướng A "Nhật ký da" (hồng gỗ, Lora + Be Vietnam Pro, thanh điều hướng Material 3) | DONE | flutter analyze sạch, flutter test 29/29; ảnh soát 8 màn. Chưa chạy trên máy thật |
| T-34 | Landing: nút "Tải cho Android" trỏ thư mục Google Drive chứa APK; câu hỏi cách cài APK | DONE | Chưa lên trang đang chạy (cần T-26). Chỉ đặt APK vào Drive sau khi T-14 xong |
| T-35 | Bật đăng nhập Google: tạo OAuth client (Web + Android SHA-1) trên Google Cloud của công ty, đặt `GOOGLE_CLIENT_IDS` trên server, build với `GOOGLE_SERVER_CLIENT_ID`, thử trên máy thật | TODO | Mã đã xong; các bước: `docs/DANG_NHAP_GOOGLE.md`. Cần Caddy chuyển `/auth/*` |
| T-33 | Landing đổi theo bảng màu, font của app (hướng A) cho đồng bộ | TODO | Tuỳ chọn |
| T-21 | Kiểm thử trên thiết bị thật trước phát hành (luồng chính, từ chối quyền, mất mạng) | TODO | |
