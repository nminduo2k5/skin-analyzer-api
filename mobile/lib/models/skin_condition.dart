import 'package:flutter/material.dart';

/// Thông tin hiển thị cho từng lớp mà mô hình nhận diện.
///
/// Thứ tự phải khớp với danh sách CLASSES trong api_server.py.
/// Nội dung gợi ý chỉ là kiến thức chăm sóc da phổ thông, không phải chỉ định
/// y khoa; cần được người có chuyên môn da liễu duyệt trước khi phát hành.
class SkinCondition {
  final int classId;
  final String name;
  final Color color;
  final String description;
  final List<String> tips;

  const SkinCondition({
    required this.classId,
    required this.name,
    required this.color,
    required this.description,
    required this.tips,
  });

  static const List<SkinCondition> all = [
    SkinCondition(
      classId: 0,
      name: 'Da sạm',
      color: Color(0xFF92400E),
      description: 'Vùng da tối màu, kém đều màu hơn vùng xung quanh.',
      tips: [
        'Thoa kem chống nắng phổ rộng SPF 30 trở lên mỗi ngày, thoa lại khi ở ngoài trời lâu.',
        'Làm sạch và dưỡng ẩm đều đặn, tránh chà xát mạnh.',
        'Có thể tham khảo sản phẩm chứa vitamin C hoặc niacinamide.',
      ],
    ),
    SkinCondition(
      classId: 1,
      name: 'Đồi mồi',
      color: Color(0xFF059669),
      description:
          'Đốm nâu phẳng, thường xuất hiện ở vùng da tiếp xúc nắng nhiều.',
      tips: [
        'Chống nắng hằng ngày và che chắn khi ra ngoài.',
        'Theo dõi các đốm theo thời gian bằng lịch sử phân tích.',
        'Nếu đốm thay đổi nhanh về kích thước, màu sắc hoặc hình dạng, hãy đi khám da liễu.',
      ],
    ),
    SkinCondition(
      classId: 2,
      name: 'Lão hóa',
      color: Color(0xFF7C3AED),
      description: 'Nếp nhăn, rãnh và dấu hiệu da kém săn chắc.',
      tips: [
        'Chống nắng là bước quan trọng nhất để làm chậm lão hóa da.',
        'Dưỡng ẩm đủ; có thể tham khảo retinol nồng độ thấp vào buổi tối và tăng dần.',
        'Ngủ đủ giấc, hạn chế thuốc lá và rượu bia.',
      ],
    ),
    SkinCondition(
      classId: 3,
      name: 'Lỗ chân lông to',
      color: Color(0xFF2563EB),
      description: 'Lỗ chân lông giãn rộng, dễ thấy, thường ở vùng chữ T.',
      tips: [
        'Rửa mặt dịu nhẹ hai lần mỗi ngày.',
        'Ưu tiên sản phẩm không gây bít tắc (non-comedogenic).',
        'Có thể tham khảo BHA (salicylic acid) hoặc niacinamide; không tự nặn.',
      ],
    ),
    SkinCondition(
      classId: 4,
      name: 'Mao mạch',
      color: Color(0xFFDB2777),
      description: 'Các mạch máu nhỏ giãn, lộ rõ dưới bề mặt da.',
      tips: [
        'Tránh nước quá nóng và tẩy da chết mạnh.',
        'Dùng sản phẩm dịu nhẹ, không hương liệu, kết hợp chống nắng.',
        'Nếu muốn điều trị, hãy hỏi bác sĩ da liễu về các phương pháp phù hợp.',
      ],
    ),
    SkinCondition(
      classId: 5,
      name: 'Mụn trứng cá',
      color: Color(0xFFDC2626),
      description: 'Mụn đầu trắng, đầu đen hoặc mụn viêm.',
      tips: [
        'Vệ sinh da sạch sẽ nhưng dịu nhẹ, không nặn mụn.',
        'Có thể tham khảo sản phẩm chứa salicylic acid hoặc benzoyl peroxide.',
        'Mụn viêm nặng hoặc kéo dài nên được bác sĩ da liễu thăm khám.',
      ],
    ),
    SkinCondition(
      classId: 6,
      name: 'Nám',
      color: Color(0xFF0E7490),
      description: 'Mảng tăng sắc tố màu nâu, thường đối xứng hai bên má.',
      tips: [
        'Chống nắng nghiêm ngặt là điều quan trọng nhất.',
        'Không tự dùng kem trộn hoặc sản phẩm không rõ nguồn gốc.',
        'Điều trị nám nên theo hướng dẫn của bác sĩ da liễu.',
      ],
    ),
    SkinCondition(
      classId: 7,
      name: 'Tàn nhang',
      color: Color(0xFFEA580C),
      description: 'Đốm nâu nhỏ, thường đậm hơn khi tiếp xúc với nắng.',
      tips: [
        'Chống nắng và đội mũ rộng vành khi ra ngoài.',
        'Tàn nhang thường lành tính và không bắt buộc phải điều trị.',
        'Có thể tham khảo sản phẩm chứa vitamin C để da đều màu hơn.',
      ],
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
class ScoreGrade {
  final String label;
  final Color color;

  const ScoreGrade(this.label, this.color);

  static ScoreGrade of(int score) {
    if (score >= 80) return const ScoreGrade('Tốt', Color(0xFF16A34A));
    if (score >= 60) return const ScoreGrade('Khá', Color(0xFF1E66FF));
    if (score >= 40) return const ScoreGrade('Trung bình', Color(0xFFD97706));
    return const ScoreGrade('Cần chăm sóc', Color(0xFFDC2626));
  }
}
