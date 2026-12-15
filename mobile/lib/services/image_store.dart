// Kho ảnh của ứng dụng: lưu ảnh gốc và ảnh đã đánh dấu của mỗi lần phân tích.
//
// Trên điện thoại ảnh nằm trong thư mục tài liệu của ứng dụng; trên web (chỉ
// dùng khi phát triển) ảnh được giữ trong bộ nhớ.
export 'image_store_web.dart' if (dart.library.io) 'image_store_io.dart';
