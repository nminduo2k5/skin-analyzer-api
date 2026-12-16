/// Lỗi khi lưu ảnh kết quả ra máy, kèm thông báo tiếng Việt cho người dùng.
class ImageExportException implements Exception {
  final String message;

  const ImageExportException(this.message);

  @override
  String toString() => message;
}
