# Đề xuất hạ tầng: Clever Skincare

Người đề xuất: nhóm phát triển Clever Skincare (CleverLab). Ngày: 16/12/2026.

Để đưa app lên Google Play / App Store, ngoài landing đã chạy, em cần anh cấp máy chủ AI phân tích ảnh.

## 1. Landing page: `clever-skincare.iclever.vn`

Đã xong: chạy trên máy chủ công ty `14.225.83.198` (Caddy, HTTPS). Để cập nhật bản mới em cần quyền SSH vào thư mục web của site này.

## 2. Máy chủ AI: `clever-skincare-api.iclever.vn`

App gửi ảnh khuôn mặt lên máy chủ, máy chủ chạy 4 mô hình nhận diện 8 vấn đề da rồi trả kết quả. Ảnh chỉ xử lý trong bộ nhớ, không lưu lại.

| Hạng mục | Cấu hình đề xuất |
|---|---|
| CPU | 4 vCPU (tối thiểu), 8 vCPU nếu muốn nhanh hơn |
| RAM | 8 GB (đo thực tế: một tiến trình dùng khoảng 1,5–1,8 GB) |
| Ổ đĩa | 30 GB SSD (mô hình khoảng 550 MB, thư viện khoảng 3 GB, cơ sở dữ liệu tài khoản rất nhỏ) |
| Cơ sở dữ liệu | PostgreSQL cài cùng máy (tài khoản, hồ sơ, kết quả phân tích; không lưu ảnh), sao lưu hằng ngày giữ 30 ngày |
| Hệ điều hành | Ubuntu 22.04 hoặc 24.04 |
| GPU | Không bắt buộc |

Tốc độ dự kiến trên máy 4 vCPU không GPU: khoảng 10–25 giây một ảnh. Nếu cần nhanh (khoảng 1–2 giây một ảnh) thì cần máy có GPU NVIDIA từ 8 GB VRAM, chi phí cao hơn nhiều; nên bắt đầu bằng máy CPU rồi nâng cấp khi có nhiều người dùng.

HTTPS bắt buộc vì app Android bản phát hành chặn kết nối không mã hoá. Đề xuất đi qua Cloudflare (bật proxy cho bản ghi DNS, hoặc dùng Cloudflare Tunnel để không phải mở cổng ra Internet). Tên miền dùng một cấp (`clever-skincare-api.iclever.vn`) để chứng chỉ miễn phí của Cloudflare tự áp dụng.

Sau khi cấp máy, em cần: địa chỉ IP và tài khoản SSH (hoặc token Cloudflare Tunnel), và quyền tạo bản ghi DNS `clever-skincare-api`.

## 3. Việc em làm sau khi được cấp

1. Cài máy chủ AI, chạy thử, gửi anh link `/health` để kiểm tra.
2. Build app trỏ về máy chủ mới và nộp lên các store (cần thêm tài khoản Google Play Console và Apple Developer của công ty, em sẽ đề xuất riêng).
