/// Danh mục sản phẩm của các đối tác hợp tác với Clever Skincare.
///
/// LƯU Ý TRƯỚC KHI PHÁT HÀNH: các mục dưới đây là DỮ LIỆU MẪU, chưa phải đối
/// tác thật. Chỉ đưa vào đây sản phẩm của thương hiệu đã ký hợp tác với iClever
/// (hoặc lấy từ máy chủ), và mô tả không được hứa hẹn chữa bệnh.
class Product {
  final String name;
  final String desc;
  final String price;

  /// Thương hiệu / nhà phân phối đối tác.
  final String partner;

  /// Các lớp vấn đề da (class_id) mà sản phẩm hướng tới.
  /// Rỗng nghĩa là sản phẩm chăm sóc cơ bản cho mọi loại da.
  final List<int> forClassIds;

  const Product({
    required this.name,
    required this.desc,
    required this.price,
    required this.partner,
    this.forClassIds = const [],
  });
}

/// Danh mục hiện là dữ liệu mẫu: giao diện hiện nhãn để người dùng không
/// tưởng đó là sản phẩm thật. Đổi thành false khi có danh mục đối tác thật.
const bool productCatalogIsSample = true;

const List<Product> productCatalog = [
  Product(
    name: 'Tinh chất BHA 2% làm sạch lỗ chân lông',
    desc: 'Salicylic acid • Da dầu, da mụn',
    price: '350.000đ',
    partner: 'Đối tác mẫu A',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'Kem chống nắng phổ rộng SPF 50+',
    desc: 'Chống UVA/UVB • Mỏng nhẹ, dùng hằng ngày',
    price: '420.000đ',
    partner: 'Đối tác mẫu B',
    forClassIds: [0, 1, 2, 4, 6, 7],
  ),
  Product(
    name: 'Serum vitamin C 10%',
    desc: 'Chống oxy hoá • Hỗ trợ da đều màu',
    price: '390.000đ',
    partner: 'Đối tác mẫu A',
    forClassIds: [0, 6, 7],
  ),
  Product(
    name: 'Kem dưỡng phục hồi cho da nhạy cảm',
    desc: 'Không hương liệu • Ceramide, panthenol',
    price: '310.000đ',
    partner: 'Đối tác mẫu C',
    forClassIds: [2, 4],
  ),
  Product(
    name: 'Sữa rửa mặt dịu nhẹ',
    desc: 'pH cân bằng • Mọi loại da',
    price: '220.000đ',
    partner: 'Đối tác mẫu C',
  ),
];

/// Sản phẩm đối tác phù hợp với một vấn đề da, tối đa [limit] mục.
List<Product> productsFor(int classId, {int limit = 2}) => productCatalog
    .where((p) => p.forClassIds.contains(classId))
    .take(limit)
    .toList();
