# Tiến độ thiết kế — Clever Skincare

Theo `UI_UX_MASTER_PROMPT.md` (bộ quy chuẩn Android của công ty).

| Phase | Trạng thái | Hiện vật | Ghi chú |
|---|---|---|---|
| Audit giao diện hiện tại | DONE | Ảnh chụp 8 màn (tạo bằng `mobile/test_shots`, không commit) | Nền gradient xanh có hình tròn trang trí, chữ rất đậm (w800–w900), icon lấp lánh, thẻ giống nhau đổ bóng xám: cảm giác "app AI mẫu", chưa hợp người dùng nữ quan tâm skincare |
| D03 — 3 hướng thiết kế (G1) | APPROVED | `D03_directions/*.html`, `*.png` (360×800 dp), sinh bằng `gen.py` | Chủ dự án chọn **A. Nhật ký da** (16/12/2026) |
| Áp dụng hướng A vào app | DONE | `mobile/lib/theme/app_theme.dart`, `common_widgets.dart`, các màn trong `mobile/lib/screens/` | Soát bằng ảnh chụp 8 màn; chữ phụ đổi #76626B, xanh #4F7560 để đạt tương phản ≥ 4,5 |

## D03 — Ba hướng cho màn Trang chủ (cùng nội dung)

Font đều có đủ dấu tiếng Việt, đóng gói sẵn trong app (OFL): Lora (chữ có chân), Be Vietnam Pro.

| | A. Nhật ký da | B. Dịu nhẹ | C. Sắc đêm |
|---|---|---|---|
| Ý tưởng | Cuốn sổ chăm da, kiểu tạp chí làm đẹp | Phòng khám da liễu nhẹ nhàng, rõ số liệu | Chu trình dưỡng da buổi tối, sang |
| Từ khoá | ấm, thanh lịch, biên tập | sạch, tin cậy, dịu | sâu, sang, tập trung |
| Màu | nền #F8F3F1, chữ #33242A, chính #A8475F (hồng gỗ), phụ #5F8570 (xanh xô thơm) | nền #FFFFFF, khối #F6F2F8, chữ #2E2635, chính #7B5C8E (tím hoa cà), phụ #3F7F6B | nền #211820, chữ #F4EAE6, chính #E2C08F (vàng sâm panh), phụ #A3C7AB |
| Chữ | Lora cho lời chào và điểm, Be Vietnam Pro cho nội dung | chỉ Be Vietnam Pro | Lora + Be Vietnam Pro |
| Điểm da | vòng tròn mảnh, số có chân | số lớn + thanh 0–100 | vòng tròn lớn ở giữa |
| Ưu | khác hẳn app AI thông thường, nữ tính mà không sến | dễ đọc số liệu, cảm giác y khoa đáng tin | nổi bật, khác biệt nhất |
| Nhược / rủi ro | chữ có chân cần đủ cỡ để dễ đọc | ít cá tính hơn | nền tối kém hợp xem ảnh da ban ngày; cần kiểm tra tương phản kỹ |

Tương phản (đã tính theo công thức WCAG):

- Nút chính: A trắng/#A8475F 5,63; B trắng/#7B5C8E 5,58; C #2A1C14/#E2C08F 9,55. Đạt AA.
- Chữ phụ: A #85717A/#F8F3F1 4,11 và xanh #5F8570/trắng 4,14; B #776C82/#F6F2F8 4,46. **Chưa đạt 4,5**: khi làm chi tiết phải đậm thêm một chút. C #B9A6AE/#211820 7,51 đạt.
