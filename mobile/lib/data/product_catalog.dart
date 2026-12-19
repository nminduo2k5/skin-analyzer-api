/// Danh mục sản phẩm chăm sóc da gợi ý theo từng vấn đề da.
///
/// Đây là sản phẩm phổ biến của các hãng trên thị trường, KHÔNG phải đối tác
/// của iClever: không ghi giá, không ghi "đối tác", mô tả chỉ nêu thành phần
/// và loại da, không hứa hẹn chữa bệnh. Ảnh lấy từ Open Beauty Facts
/// (CC BY-SA 3.0), nguồn từng ảnh: `assets/products/SOURCES.md`.
///
/// Mã lớp (class_id) khớp `SkinCondition`: 0 da sạm, 1 đồi mồi, 2 lão hóa,
/// 3 lỗ chân lông to, 4 mao mạch, 5 mụn trứng cá, 6 nám, 7 tàn nhang.
library;

import '../l10n/l10n.dart';

class Product {
  final String name;

  /// Tên hãng.
  final String brand;

  /// Thành phần chính • loại da phù hợp (tiếng Việt / tiếng Anh).
  final String descVi;
  final String descEn;

  /// Ảnh trong `assets/products/`.
  final String image;

  /// Các vấn đề da (class_id) sản phẩm hướng tới, quan trọng nhất đứng đầu.
  /// Rỗng nghĩa là sản phẩm chăm sóc cơ bản cho mọi loại da.
  final List<int> forClassIds;

  const Product({
    required this.name,
    required this.brand,
    required this.descVi,
    required this.descEn,
    required this.image,
    this.forClassIds = const [],
  });

  /// Thành phần chính • loại da phù hợp, theo ngôn ngữ đang hiển thị.
  String get desc => AppLang.t(descVi, descEn);
}

String get productImageCredit => AppLang.t(
  'Ảnh sản phẩm: Open Beauty Facts (CC BY-SA 3.0).',
  'Product images: Open Beauty Facts (CC BY-SA 3.0).',
);

const List<Product> productCatalog = [
  // Mụn trứng cá, lỗ chân lông to
  Product(
    name: 'Effaclar Duo+M',
    brand: 'La Roche-Posay',
    descVi: 'Niacinamide, LHA, procerad • Da dầu, da mụn',
    descEn: 'Niacinamide, LHA, procerad • Oily, acne-prone skin',
    image: 'assets/products/lrp_effaclar_duo.jpg',
    forClassIds: [5],
  ),
  Product(
    name: 'Blemish Control Cleanser',
    brand: 'CeraVe',
    descVi: 'Salicylic acid 2%, niacinamide • Da dầu, da mụn',
    descEn: 'Salicylic acid 2%, niacinamide • Oily, acne-prone skin',
    image: 'assets/products/cerave_blemish_cleanser.jpg',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'Effaclar Purifying Foaming Gel',
    brand: 'La Roche-Posay',
    descVi: 'Gel rửa mặt tạo bọt, kẽm PCA • Da dầu, da mụn',
    descEn: 'Foaming gel cleanser, zinc PCA • Oily, acne-prone skin',
    image: 'assets/products/lrp_effaclar_gel.jpg',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'Sébium Gel Moussant',
    brand: 'Bioderma',
    descVi: 'Gel rửa mặt dịu nhẹ, kẽm, đồng • Da hỗn hợp, da dầu',
    descEn: 'Gentle gel cleanser, zinc, copper • Combination to oily skin',
    image: 'assets/products/bioderma_sebium.jpg',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'Cleanance Cleansing Gel',
    brand: 'Avène',
    descVi: 'Gel rửa mặt không xà phòng • Da dầu, da mụn',
    descEn: 'Soap-free gel cleanser • Oily, acne-prone skin',
    image: 'assets/products/avene_cleanance.jpg',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'Normaderm Phytosolution',
    brand: 'Vichy',
    descVi: 'Salicylic acid, hyaluronic acid • Da dầu, da mụn',
    descEn: 'Salicylic acid, hyaluronic acid • Oily, acne-prone skin',
    image: 'assets/products/vichy_normaderm.jpg',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'Low pH Good Morning Gel Cleanser',
    brand: 'COSRX',
    descVi: 'BHA, dầu tràm trà, pH thấp • Da dầu, da nhạy cảm',
    descEn: 'BHA, tea tree oil, low pH • Oily, sensitive skin',
    image: 'assets/products/cosrx_low_ph.jpg',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'AHA BHA PHA 30 Days Miracle Acne Clear Foam',
    brand: 'Some By Mi',
    descVi: 'AHA, BHA, PHA, rau má • Da dầu, da mụn',
    descEn: 'AHA, BHA, PHA, centella • Oily, acne-prone skin',
    image: 'assets/products/somebymi_aha_bha.jpg',
    forClassIds: [5, 3],
  ),
  Product(
    name: 'SA Smoothing Cleanser',
    brand: 'CeraVe',
    descVi: 'Salicylic acid, ceramide • Da sần, lỗ chân lông to',
    descEn: 'Salicylic acid, ceramides • Rough skin, enlarged pores',
    image: 'assets/products/cerave_sa_cleanser.jpg',
    forClassIds: [3, 5],
  ),
  Product(
    name: 'Gentle Black Deep Cleansing Oil',
    brand: 'Dear, Klairs',
    descVi: 'Dầu tẩy trang thực vật • Làm sạch bã nhờn, mụn đầu đen',
    descEn: 'Plant-based cleansing oil • Clears sebum and blackheads',
    image: 'assets/products/klairs_cleansing_oil.jpg',
    forClassIds: [3],
  ),
  Product(
    name: 'AHA 30% + BHA 2% Peeling Solution',
    brand: 'The Ordinary',
    descVi: 'Tẩy da chết hoá học nồng độ cao • Tối đa 1 lần/tuần',
    descEn: 'High-strength chemical exfoliant • Max once a week',
    image: 'assets/products/to_aha_bha.jpg',
    forClassIds: [3, 0],
  ),

  // Nám, tàn nhang, đồi mồi, da sạm
  Product(
    name: 'Anti-Pigment Day Cream SPF 30',
    brand: 'Eucerin',
    descVi: 'Thiamidol, SPF 30 • Da có đốm nâu, nám',
    descEn: 'Thiamidol, SPF 30 • Dark spots, melasma',
    image: 'assets/products/eucerin_anti_pigment.jpg',
    forClassIds: [6, 1, 7, 0],
  ),
  Product(
    name: 'Pigmentbio Night Renewer',
    brand: 'Bioderma',
    descVi: 'Kem đêm, AHA, vitamin C • Da xỉn màu, có đốm nâu',
    descEn: 'Night cream, AHA, vitamin C • Dull skin, dark spots',
    image: 'assets/products/bioderma_pigmentbio.jpg',
    forClassIds: [6, 1, 0, 7],
  ),
  Product(
    name: 'Photoderm Spot-Age SPF 50+',
    brand: 'Bioderma',
    descVi: 'Chống nắng dạng gel-kem, chống oxy hoá • Da có đốm nâu',
    descEn: 'Gel-cream sunscreen, antioxidants • Dark spots',
    image: 'assets/products/bioderma_photoderm_spot.jpg',
    forClassIds: [1, 6, 7, 2],
  ),
  Product(
    name: 'Anthelios UVMune 400 SPF 50+',
    brand: 'La Roche-Posay',
    descVi: 'Chống nắng phổ rộng UVA/UVB • Mọi loại da',
    descEn: 'Broad-spectrum UVA/UVB sunscreen • All skin types',
    image: 'assets/products/lrp_anthelios.jpg',
    forClassIds: [7, 6, 1, 0, 2],
  ),
  Product(
    name: 'Oil Control Sun Gel-Cream SPF 50+',
    brand: 'Eucerin',
    descVi: 'Chống nắng kiềm dầu, khô ráo • Da dầu, da mụn',
    descEn: 'Oil-control, dry-touch sunscreen • Oily, acne-prone skin',
    image: 'assets/products/eucerin_oil_control.jpg',
    forClassIds: [7, 6, 0, 5],
  ),
  Product(
    name: 'Invisible Hydrating Sunscreen SPF 50',
    brand: 'CeraVe',
    descVi: 'Chống nắng, 3 loại ceramide • Da khô, da thường',
    descEn: 'Sunscreen, 3 essential ceramides • Dry to normal skin',
    image: 'assets/products/cerave_spf50.jpg',
    forClassIds: [0, 7, 6, 1, 2],
  ),
  Product(
    name: 'Lait Solaire SPF 50+',
    brand: 'Avène',
    descVi: 'Sữa chống nắng, nước khoáng Avène • Da nhạy cảm',
    descEn: 'Sunscreen lotion, Avène thermal water • Sensitive skin',
    image: 'assets/products/avene_sun.jpg',
    forClassIds: [0, 7, 6, 1],
  ),

  // Lão hóa
  Product(
    name: 'Retinol 1% in Squalane',
    brand: 'The Ordinary',
    descVi: 'Retinol, squalane • Dùng buổi tối, bắt đầu 2–3 lần/tuần',
    descEn: 'Retinol, squalane • Use at night, start 2–3 times a week',
    image: 'assets/products/to_retinol.jpg',
    forClassIds: [2],
  ),
  Product(
    name: 'Hyalu B5 Serum',
    brand: 'La Roche-Posay',
    descVi: 'Hyaluronic acid, vitamin B5 • Da thiếu ẩm, có nếp nhăn',
    descEn: 'Hyaluronic acid, vitamin B5 • Dehydrated skin, wrinkles',
    image: 'assets/products/lrp_hyalu_b5.jpg',
    forClassIds: [2],
  ),
  Product(
    name: 'Hyaluron-Filler + Elasticity SPF 15',
    brand: 'Eucerin',
    descVi: 'Hyaluronic acid, collagen peptide • Da kém săn chắc',
    descEn: 'Hyaluronic acid, collagen peptides • Loss of firmness',
    image: 'assets/products/eucerin_hyaluron.jpg',
    forClassIds: [2],
  ),
  Product(
    name: 'Retinol Boost Cream',
    brand: 'Neutrogena',
    descVi: 'Retinol, myrtle • Da có nếp nhăn',
    descEn: 'Retinol, myrtle • Wrinkles',
    image: 'assets/products/neutrogena_retinol.jpg',
    forClassIds: [2],
  ),
  Product(
    name: 'Regenerist Retinol24 Night',
    brand: 'Olay',
    descVi: 'Kem đêm, retinoid, niacinamide • Da có nếp nhăn',
    descEn: 'Night cream, retinoid, niacinamide • Wrinkles',
    image: 'assets/products/olay_retinol24.jpg',
    forClassIds: [2, 0],
  ),
  Product(
    name: 'Minéral 89 Booster',
    brand: 'Vichy',
    descVi: 'Hyaluronic acid, khoáng núi lửa • Mọi loại da',
    descEn: 'Hyaluronic acid, volcanic minerals • All skin types',
    image: 'assets/products/vichy_mineral89.jpg',
    forClassIds: [2],
  ),

  // Mao mạch, da đỏ, da nhạy cảm
  Product(
    name: 'Toleriane Rosaliac AR Concentrate',
    brand: 'La Roche-Posay',
    descVi: 'Kem dưỡng cho da dễ đỏ • Da nhạy cảm',
    descEn: 'Moisturizer for redness-prone skin • Sensitive skin',
    image: 'assets/products/lrp_rosaliac.jpg',
    forClassIds: [4],
  ),
  Product(
    name: 'Antirougeurs Rosamed SPF 50+',
    brand: 'Avène',
    descVi: 'Kem dưỡng có chống nắng • Da dễ đỏ, lộ mao mạch',
    descEn: 'Moisturizer with SPF • Redness, visible capillaries',
    image: 'assets/products/avene_antirougeurs.jpg',
    forClassIds: [4],
  ),
  Product(
    name: 'Cicaplast Baume B5+',
    brand: 'La Roche-Posay',
    descVi: 'Panthenol 5%, madecassoside • Da kích ứng, khô ráp',
    descEn: 'Panthenol 5%, madecassoside • Irritated, dry, rough skin',
    image: 'assets/products/lrp_cicaplast.jpg',
    forClassIds: [4, 5],
  ),
  Product(
    name: 'Cicalfate+ Repairing Cream',
    brand: 'Avène',
    descVi: 'Đồng, kẽm, sucralfate • Da kích ứng',
    descEn: 'Copper, zinc, sucralfate • Irritated skin',
    image: 'assets/products/avene_cicalfate.jpg',
    forClassIds: [4],
  ),
  Product(
    name: 'Madagascar Centella Ampoule',
    brand: 'SKIN1004',
    descVi: 'Chiết xuất rau má • Da nhạy cảm, dễ đỏ',
    descEn: 'Centella extract • Sensitive, redness-prone skin',
    image: 'assets/products/skin1004_centella.jpg',
    forClassIds: [4, 5],
  ),

  // Chăm sóc cơ bản cho mọi loại da
  Product(
    name: 'Hydrating Facial Cleanser',
    brand: 'CeraVe',
    descVi: 'Sữa rửa mặt, ceramide, hyaluronic acid • Da thường, da khô',
    descEn: 'Cleanser, ceramides, hyaluronic acid • Normal to dry skin',
    image: 'assets/products/cerave_hydrating_cleanser.jpg',
  ),
  Product(
    name: 'Gentle Skin Cleanser',
    brand: 'Cetaphil',
    descVi: 'Sữa rửa mặt dịu nhẹ • Mọi loại da, da nhạy cảm',
    descEn: 'Gentle cleanser • All skin types, sensitive skin',
    image: 'assets/products/cetaphil_cleanser.jpg',
  ),
  Product(
    name: 'Sensibio H2O',
    brand: 'Bioderma',
    descVi: 'Nước tẩy trang micellar • Da nhạy cảm',
    descEn: 'Micellar cleansing water • Sensitive skin',
    image: 'assets/products/bioderma_sensibio.jpg',
  ),
  Product(
    name: 'Moisturising Cream',
    brand: 'CeraVe',
    descVi: 'Kem dưỡng ẩm, 3 loại ceramide • Da khô',
    descEn: 'Moisturizing cream, 3 essential ceramides • Dry skin',
    image: 'assets/products/cerave_moisturising_cream.jpg',
  ),
  Product(
    name: 'Toleriane Sensitive Riche',
    brand: 'La Roche-Posay',
    descVi: 'Kem dưỡng tối giản thành phần • Da khô, nhạy cảm',
    descEn: 'Minimal-ingredient moisturizer • Dry, sensitive skin',
    image: 'assets/products/lrp_toleriane.jpg',
  ),
  Product(
    name: 'Hyaluronic Acid 2% + B5',
    brand: 'The Ordinary',
    descVi: 'Serum cấp ẩm • Mọi loại da',
    descEn: 'Hydrating serum • All skin types',
    image: 'assets/products/to_hyaluronic.jpg',
  ),
  Product(
    name: 'Eau Thermale Spray',
    brand: 'Avène',
    descVi: 'Xịt khoáng làm dịu • Mọi loại da',
    descEn: 'Soothing thermal water spray • All skin types',
    image: 'assets/products/avene_thermal_water.jpg',
  ),
];

/// Sản phẩm phù hợp với một vấn đề da, tối đa [limit] mục.
/// Sản phẩm có vấn đề này ở vị trí đầu danh sách `forClassIds` được ưu tiên.
List<Product> productsFor(int classId, {int limit = 2}) {
  final matched = [
    for (final p in productCatalog)
      if (p.forClassIds.contains(classId)) p,
  ];
  // Sắp xếp ổn định theo vị trí của classId trong forClassIds.
  final ranked = [for (var i = 0; i < matched.length; i++) (i, matched[i])]
    ..sort((a, b) {
      final ra = a.$2.forClassIds.indexOf(classId);
      final rb = b.$2.forClassIds.indexOf(classId);
      return ra != rb ? ra - rb : a.$1 - b.$1;
    });
  return [for (final r in ranked.take(limit)) r.$2];
}
