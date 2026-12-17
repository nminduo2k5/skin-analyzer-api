import 'package:flutter/material.dart';

/// Thông tin hiển thị cho từng lớp mà mô hình nhận diện.
///
/// Thứ tự phải khớp với danh sách CLASSES trong api_server.py.
/// Nội dung gợi ý chỉ là kiến thức chăm sóc da phổ thông, không phải chỉ định
/// y khoa; cần được người có chuyên môn da liễu duyệt trước khi phát hành.
/// Thứ tự trình bày: thói quen sống → chăm sóc da → khi nào nên đi khám.
class SkinCondition {
  final int classId;
  final String name;
  final Color color;

  /// Một câu giải thích vấn đề bằng ngôn ngữ thường ngày.
  final String description;

  /// Thói quen sống nên duy trì: gốc rễ của làn da khoẻ.
  final List<String> lifestyle;

  /// Các bước chăm sóc da hằng ngày.
  final List<String> care;

  /// Khi nào nên gặp bác sĩ da liễu.
  final String seeDoctor;

  const SkinCondition({
    required this.classId,
    required this.name,
    required this.color,
    required this.description,
    required this.lifestyle,
    required this.care,
    required this.seeDoctor,
  });

  static const List<SkinCondition> all = [
    SkinCondition(
      classId: 0,
      name: 'Da sạm',
      color: Color(0xFF92400E),
      description:
          'Một số vùng da tối màu hơn xung quanh, khiến gương mặt trông mệt '
          'và kém tươi. Thường do nắng, thiếu ngủ hoặc da thiếu ẩm lâu ngày.',
      lifestyle: [
        'Ngủ đủ 7–8 tiếng và cố định giờ đi ngủ: da tái tạo mạnh nhất vào ban đêm.',
        'Uống đủ nước, thêm rau xanh và trái cây giàu vitamin C (cam, ổi, kiwi) vào bữa ăn.',
        'Che chắn khi ra đường từ 10h đến 15h: mũ rộng vành, khẩu trang, áo chống nắng.',
      ],
      care: [
        'Thoa kem chống nắng SPF 30+ mỗi sáng, kể cả ngày râm, và thoa lại sau 2–3 giờ khi ở ngoài trời.',
        'Làm sạch dịu nhẹ, dưỡng ẩm đều đặn; tránh chà xát hay tẩy da chết quá tay.',
        'Cân nhắc sản phẩm có vitamin C hoặc niacinamide để da đều màu hơn theo thời gian.',
      ],
      seeDoctor:
          'Nếu vùng sạm lan rộng nhanh, kèm ngứa, bong tróc hoặc không cải thiện '
          'sau 2–3 tháng chăm sóc đều đặn.',
    ),
    SkinCondition(
      classId: 1,
      name: 'Đồi mồi',
      color: Color(0xFF059669),
      description:
          'Những đốm nâu phẳng, thường gặp ở vùng da phơi nắng nhiều năm như '
          'má, trán, mu bàn tay.',
      lifestyle: [
        'Hạn chế phơi nắng trực tiếp, nhất là buổi trưa; đi xe máy nên mặc áo dài tay và đeo găng.',
        'Ăn nhiều thực phẩm chống oxy hoá: cà chua, cà rốt, trà xanh, các loại hạt.',
        'Không hút thuốc: khói thuốc làm da lão hoá và xuất hiện đốm sớm hơn.',
      ],
      care: [
        'Chống nắng hằng ngày là cách tốt nhất để đốm không đậm thêm và không xuất hiện đốm mới.',
        'Dưỡng ẩm đầy đủ để hàng rào bảo vệ da khoẻ mạnh.',
        'Chụp lại bằng Clever Skincare mỗi tháng để theo dõi kích thước và màu của đốm.',
      ],
      seeDoctor:
          'Đi khám sớm nếu đốm to lên nhanh, bờ nham nhở, nhiều màu, ngứa hoặc '
          'chảy máu: đây là dấu hiệu cần bác sĩ kiểm tra trực tiếp.',
    ),
    SkinCondition(
      classId: 2,
      name: 'Lão hóa',
      color: Color(0xFF7C3AED),
      description:
          'Nếp nhăn, rãnh mảnh và da kém săn chắc. Đây là quá trình tự nhiên '
          'nhưng nắng, thiếu ngủ và căng thẳng khiến nó đến sớm hơn.',
      lifestyle: [
        'Ngủ đủ giấc và nằm ngửa khi có thể để giảm nếp gấp trên mặt.',
        'Ăn đủ đạm (cá, trứng, đậu) và chất béo tốt (cá hồi, bơ, hạt) để da có nguyên liệu tái tạo.',
        'Vận động 30 phút mỗi ngày, hạn chế đường, rượu bia và thuốc lá.',
      ],
      care: [
        'Chống nắng mỗi ngày: phần lớn dấu hiệu lão hoá sớm trên mặt đến từ ánh nắng.',
        'Dưỡng ẩm sáng và tối; da đủ ẩm trông căng và mịn hơn rõ rệt.',
        'Có thể bắt đầu retinol nồng độ thấp vào buổi tối, 2–3 lần mỗi tuần rồi tăng dần.',
      ],
      seeDoctor:
          'Nếu muốn các phương pháp chuyên sâu (laser, tiêm, peel), hãy tìm bác '
          'sĩ da liễu tại cơ sở được cấp phép.',
    ),
    SkinCondition(
      classId: 3,
      name: 'Lỗ chân lông to',
      color: Color(0xFF2563EB),
      description:
          'Lỗ chân lông giãn rộng, dễ thấy ở mũi, trán, cằm. Thường đi kèm da '
          'tiết nhiều dầu hoặc bít tắc lâu ngày.',
      lifestyle: [
        'Giảm đồ chiên rán, đồ ngọt và sữa nếu bạn thấy da đổ dầu nhiều hơn sau khi ăn.',
        'Thay vỏ gối 2 lần mỗi tuần, lau màn hình điện thoại thường xuyên.',
        'Hạn chế chạm tay lên mặt trong ngày.',
      ],
      care: [
        'Rửa mặt dịu nhẹ sáng và tối; tẩy trang kỹ nếu có trang điểm hoặc kem chống nắng.',
        'Chọn sản phẩm ghi "non-comedogenic" (không gây bít tắc).',
        'BHA (salicylic acid) 2–3 lần mỗi tuần giúp làm sạch sâu trong lỗ chân lông; tuyệt đối không tự nặn.',
      ],
      seeDoctor:
          'Nếu kèm mụn viêm nhiều hoặc da quá nhờn dù đã chăm sóc đúng cách vài tháng.',
    ),
    SkinCondition(
      classId: 4,
      name: 'Mao mạch',
      color: Color(0xFFDB2777),
      description:
          'Các mạch máu nhỏ giãn ra, lộ rõ thành tia đỏ dưới da, hay gặp ở '
          'cánh mũi và gò má. Da vùng này thường nhạy cảm.',
      lifestyle: [
        'Tránh thay đổi nhiệt độ đột ngột: phòng lạnh ra nắng gắt, xông hơi, tắm nước quá nóng.',
        'Hạn chế rượu bia, đồ cay nóng: những thứ dễ làm mặt đỏ bừng.',
        'Giữ tinh thần thư giãn; căng thẳng kéo dài làm da dễ đỏ hơn.',
      ],
      care: [
        'Rửa mặt bằng nước mát hoặc ấm, thấm khô nhẹ, không chà khăn.',
        'Chọn sản phẩm dịu nhẹ, không hương liệu, không cồn; tạm ngưng tẩy da chết mạnh.',
        'Chống nắng mỗi ngày, ưu tiên kem chống nắng dành cho da nhạy cảm.',
      ],
      seeDoctor:
          'Mao mạch đã giãn khó tự mất đi; nếu muốn cải thiện rõ, bác sĩ da liễu '
          'có thể tư vấn phương pháp phù hợp.',
    ),
    SkinCondition(
      classId: 5,
      name: 'Mụn trứng cá',
      color: Color(0xFFDC2626),
      description:
          'Mụn đầu trắng, đầu đen hoặc mụn viêm sưng đỏ, xuất hiện khi lỗ chân '
          'lông bị bít tắc bởi dầu và tế bào chết.',
      lifestyle: [
        'Ngủ trước 23h và giảm căng thẳng: thức khuya là "chất xúc tác" quen thuộc của mụn.',
        'Hạn chế đồ ngọt, trà sữa, đồ chiên; uống đủ nước và ăn nhiều rau.',
        'Giữ mọi thứ chạm vào mặt luôn sạch: vỏ gối, khẩu trang, điện thoại, cọ trang điểm.',
      ],
      care: [
        'Rửa mặt 2 lần mỗi ngày với sữa rửa mặt dịu nhẹ; không chà mạnh, không nặn mụn.',
        'Dùng sản phẩm chứa salicylic acid hoặc benzoyl peroxide cho vùng mụn, bắt đầu từ nồng độ thấp.',
        'Vẫn dưỡng ẩm và chống nắng bằng sản phẩm mỏng nhẹ, không gây bít tắc.',
      ],
      seeDoctor:
          'Nếu mụn viêm sưng đau, mụn bọc, để lại sẹo, hoặc không đỡ sau 6–8 '
          'tuần tự chăm sóc.',
    ),
    SkinCondition(
      classId: 6,
      name: 'Nám',
      color: Color(0xFF0E7490),
      description:
          'Mảng nâu loang, thường đối xứng hai bên má, trán. Nắng, nội tiết và '
          'nhiệt là những yếu tố khiến nám đậm lên.',
      lifestyle: [
        'Tránh nắng và cả nhiệt: hạn chế đứng bếp, xông hơi lâu vì nhiệt cũng làm nám đậm hơn.',
        'Ngủ đủ, giữ tinh thần thoải mái; nội tiết ổn định giúp nám dễ kiểm soát hơn.',
        'Ăn nhiều rau củ quả tươi, hạn chế thức ăn chế biến sẵn.',
      ],
      care: [
        'Chống nắng nghiêm ngặt mỗi ngày, ưu tiên loại có màu (tinted) để chắn cả ánh sáng nhìn thấy.',
        'Không dùng kem trộn, kem "trắng cấp tốc" hay sản phẩm không rõ nguồn gốc.',
        'Kiên trì: nám cải thiện chậm, thường cần nhiều tháng chăm sóc đều đặn.',
      ],
      seeDoctor:
          'Nên khám da liễu để xác định đúng loại nám và có phác đồ phù hợp, '
          'nhất là khi nám xuất hiện trong thai kỳ hoặc khi dùng thuốc nội tiết.',
    ),
    SkinCondition(
      classId: 7,
      name: 'Tàn nhang',
      color: Color(0xFFEA580C),
      description:
          'Những đốm nâu nhỏ li ti, đậm hơn vào mùa nắng. Tàn nhang lành tính '
          'và nhiều người coi đó là nét riêng.',
      lifestyle: [
        'Đội mũ rộng vành, đeo kính râm khi ra ngoài; tránh nắng gắt buổi trưa.',
        'Bổ sung trái cây, rau củ nhiều màu sắc giàu chất chống oxy hoá.',
        'Tàn nhang là đặc điểm tự nhiên: chăm sóc để da khoẻ, không cần quá lo lắng.',
      ],
      care: [
        'Chống nắng mỗi ngày để đốm không đậm thêm.',
        'Vitamin C buổi sáng giúp da sáng và đều màu hơn.',
        'Dưỡng ẩm đủ để da luôn mịn và khoẻ.',
      ],
      seeDoctor:
          'Nếu một đốm khác hẳn các đốm còn lại, to lên nhanh hoặc đổi màu, hãy '
          'đi khám để kiểm tra.',
    ),
  ];

  static SkinCondition? byId(int classId) {
    if (classId < 0 || classId >= all.length) return null;
    return all[classId];
  }

  static Color colorFor(int classId) =>
      byId(classId)?.color ?? const Color(0xFF6B7280);

  static String nameFor(int classId, {String fallback = ''}) =>
      byId(classId)?.name ?? (fallback.isEmpty ? 'Khác' : fallback);
}

/// Xếp loại điểm da để hiển thị.
///
/// Máy chủ chỉ cho 100 điểm khi không phát hiện vấn đề nào; có vấn đề thì tối
/// đa 59 (xem skin_score trong server/api_server.py). Mức "Khá" vẫn giữ cho các
/// kết quả cũ trong lịch sử được chấm theo thang trước đây.
class ScoreGrade {
  final String label;
  final Color color;

  const ScoreGrade(this.label, this.color);

  static ScoreGrade of(int score) {
    // Cùng bảng màu với app_theme.dart, đều đạt tương phản AA trên nền trắng.
    if (score >= 80) return const ScoreGrade('Tốt', Color(0xFF4F7560));
    if (score >= 60) return const ScoreGrade('Khá', Color(0xFF3E6E7A));
    if (score >= 40) return const ScoreGrade('Trung bình', Color(0xFF9A6214));
    return const ScoreGrade('Cần chăm sóc', Color(0xFFB3402F));
  }
}
