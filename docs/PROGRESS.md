# Tiến độ — Clever Skincare

Ghi mới nhất lên đầu. Chỉ ghi kết quả đã kiểm chứng.

## 16/12/2026

- Landing đổi giao diện theo mẫu `buffer-remix.html` (nền kem, xanh bạc hà, nút pill, thẻ vuông). Font Lexend + Be Vietnam Pro thay Stolzl/Figtree vì Figtree không có dấu tiếng Việt. Kiểm chứng: chụp màn hình 1366px và 390px, không tràn ngang, không lỗi console.
- Áp dụng bộ quy chuẩn Android của công ty (`K:\DACS\App\Android\`): thêm `AGENTS.md`, `CLAUDE.md`, `docs/TASKS.md`, `docs/PROGRESS.md`.
- PR #5: lưu ảnh kết quả về máy; chuyển sang mô hình YOLO26x (`model-v2`, mAP50 0,845 trên tập kiểm định). Kiểm chứng: analyze sạch, test 18/18, build APK release 49,2 MB, pytest 9/9, chạy `/analyze` với mô hình thật.

## Trước 16/12/2026

- PR #1–#4: CI, applicationId `vn.iclever.skinai`, hướng dẫn demo local, landing page và đổi tên hiển thị "Clever Skincare".
