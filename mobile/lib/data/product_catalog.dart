/// Danh mục sản phẩm gợi ý.
///
/// LƯU Ý TRƯỚC KHI PHÁT HÀNH: tên thương hiệu và giá dưới đây là dữ liệu mẫu
/// từ bản thử nghiệm. Cần thay bằng danh mục thật của công ty (hoặc lấy từ máy
/// chủ) và đảm bảo có quyền hiển thị các thương hiệu này.
class Product {
  final String name;
  final String desc;
  final String price;

  /// Các lớp vấn đề da (class_id) mà sản phẩm hướng tới.
  /// Rỗng nghĩa là sản phẩm chăm sóc cơ bản cho mọi loại da.
  final List<int> forClassIds;

  const Product({
    required this.name,
    required this.desc,
    required this.price,
    this.forClassIds = const [],
  });
}

const List<Product> productCatalog = [
  Product(
    name: 'Serum trị mụn La Roche-Posay',
    desc: 'Salicylic Acid 2% • Giảm mụn',
    price: '450.000đ',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'Kem chống nắng Anessa',
    desc: 'SPF 50+ PA++++ • Ngăn nám',
    price: '520.000đ',
    forClassIds: [0, 1, 2, 6, 7],
  ),
  Product(
    name: 'Sữa rửa mặt CeraVe',
    desc: 'Làm sạch sâu • Giảm nhờn',
    price: '280.000đ',
  ),
  Product(
    name: 'Kem dưỡng ẩm Cetaphil',
    desc: 'Hyaluronic Acid • Cấp ẩm sâu',
    price: '380.000đ',
    forClassIds: [2, 4],
  ),
];
