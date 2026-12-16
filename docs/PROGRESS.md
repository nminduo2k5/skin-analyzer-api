# Tiến độ — Clever Skincare

Ghi mới nhất lên đầu. Chỉ ghi kết quả đã kiểm chứng.

## 16/12/2026

- Tài khoản và đồng bộ lịch sử (T-27). Server: `accounts.py`, đăng ký/đăng nhập/đăng xuất, hồ sơ, đổi mật khẩu, xoá tài khoản, đồng bộ lịch sử có dấu đã xoá để máy khác xoá theo; mật khẩu băm (werkzeug scrypt), token chỉ lưu SHA-256, khoá đăng nhập sau 5 lần sai; lỗi cơ sở dữ liệu không ảnh hưởng `/analyze`. App: `AccountService`, màn Đăng nhập/Tạo tài khoản, thẻ tài khoản ở tab Tài khoản; SQLite trên máy lên lược đồ v3 (thêm `uid`); kết quả từ máy khác hiện không ảnh. Cập nhật `privacy.html`, thêm `xoa-tai-khoan.html` (Google Play bắt buộc). Kiểm chứng: pytest 44/44, test tài khoản 24/24 trên PostgreSQL 18 thật, flutter analyze sạch, flutter test 29/29.
- Landing đã chạy tại `https://clever-skincare.iclever.vn/` (máy `14.225.83.198`, Caddy, HTTPS). Đã kiểm tra: 4 tệp trùng `origin/main`; ảnh, video, bản nháp trong `landing/` đều trả 404. Bản đang chạy là giao diện cũ, chưa có PR #7.
- Chuẩn bị deploy landing lên Cloudflare Pages: `scripts/build_landing.sh` chỉ chép 5 tệp công khai sang `build/landing` (ảnh, video trong `landing/` không bị đưa lên), `landing/_headers` thêm header bảo mật. Viết `docs/DE_XUAT_HA_TANG.md` gửi quản lý; đo thực tế server 4 mô hình dùng 1,5–1,8 GB RAM.
- Server chạy cả 4 mô hình (YOLO26x, YOLO26x-P2, YOLO11x, RT-DETR-L) và gộp khung trùng vùng. pytest 20/20. Chạy thật trên ảnh tập test: ảnh mụn (6 nhãn cụm) từ 1 vùng lên 17 vùng, đúng vị trí mụn; ảnh đồi mồi bắt đủ 2 đốm nhưng thêm 4 vùng báo nhầm; 11–23 s/ảnh trên CPU. `runs_yolo12x_*` không có trọng số nên không dùng được.
- Server kết hợp 2 mô hình: `best_p2.pt` (YOLO26x-P2, mụn trứng cá + đồi mồi) và `best.pt` (6 lớp còn lại), ánh xạ lớp theo tên, tự vẽ ảnh đánh dấu theo màu của app. pytest 18/18. Chạy thật: `/health` đủ 8 lớp; ~8–12 giây/ảnh trên CPU máy dev. Giới hạn: ảnh mụn dày đặc vẫn bị bỏ sót nhiều (xem T-24).
- Sửa lỗi ảnh chụp điện thoại không ra kết quả: server xoay ảnh theo EXIF trước khi phân tích. Ngưỡng mặc định 0.10 (theo đường cong precision/recall trên 978 ảnh kiểm định: recall ~0,86, precision ~0,70), đổi được qua `CONF_THRESHOLD`. `/health` báo tên mô hình, lớp có khớp không, ngưỡng đang dùng.
- Thang điểm mới (server): không phát hiện gì = 100; có vấn đề tối đa 59, trừ 6 mỗi loại thêm, 2 mỗi vùng thêm, sàn 10.
- Lời khuyên mỗi vấn đề viết lại theo hướng lối sống, kèm "khi nào nên đi khám" và sản phẩm đối tác (dữ liệu mẫu, có nhãn "Đối tác").
- `server/.venv` (Python 3.13, torch 2.15 CPU, ultralytics 8.3.241) thay cho môi trường conda.
- Landing đổi giao diện theo mẫu `buffer-remix.html` (nền kem, xanh bạc hà, nút pill, thẻ vuông). Font Lexend + Be Vietnam Pro thay Stolzl/Figtree vì Figtree không có dấu tiếng Việt. Kiểm chứng: chụp màn hình 1366px và 390px, không tràn ngang, không lỗi console.
- Áp dụng bộ quy chuẩn Android của công ty (`K:\DACS\App\Android\`): thêm `AGENTS.md`, `CLAUDE.md`, `docs/TASKS.md`, `docs/PROGRESS.md`.
- PR #5: lưu ảnh kết quả về máy; chuyển sang mô hình YOLO26x (`model-v2`, mAP50 0,845 trên tập kiểm định). Kiểm chứng: analyze sạch, test 18/18, build APK release 49,2 MB, pytest 9/9, chạy `/analyze` với mô hình thật.

## Trước 16/12/2026

- PR #1–#4: CI, applicationId `vn.iclever.skinai`, hướng dẫn demo local, landing page và đổi tên hiển thị "Clever Skincare".
