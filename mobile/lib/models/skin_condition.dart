import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Thông tin hiển thị cho từng lớp mà mô hình nhận diện.
///
/// Thứ tự phải khớp với danh sách CLASSES trong api_server.py.
/// Nội dung gợi ý chỉ là kiến thức chăm sóc da phổ thông, không phải chỉ định
/// y khoa; cần được người có chuyên môn da liễu duyệt trước khi phát hành.
/// Thứ tự trình bày: thói quen sống → chăm sóc da → khi nào nên đi khám.
///
/// Mỗi nội dung có bản tiếng Việt (`...Vi`) và tiếng Anh (`...En`); các getter
/// `name`, `description`, ... trả về bản theo ngôn ngữ hiện tại ([AppLang]).
class SkinCondition {
  final int classId;
  final String nameVi;
  final String nameEn;
  final Color color;

  /// Một câu giải thích vấn đề bằng ngôn ngữ thường ngày.
  final String descriptionVi;
  final String descriptionEn;

  /// Thói quen sống nên duy trì: gốc rễ của làn da khoẻ.
  final List<String> lifestyleVi;
  final List<String> lifestyleEn;

  /// Các bước chăm sóc da hằng ngày.
  final List<String> careVi;
  final List<String> careEn;

  /// Khi nào nên gặp bác sĩ da liễu.
  final String seeDoctorVi;
  final String seeDoctorEn;

  const SkinCondition({
    required this.classId,
    required this.nameVi,
    required this.nameEn,
    required this.color,
    required this.descriptionVi,
    required this.descriptionEn,
    required this.lifestyleVi,
    required this.lifestyleEn,
    required this.careVi,
    required this.careEn,
    required this.seeDoctorVi,
    required this.seeDoctorEn,
  });

  String get name => AppLang.t(nameVi, nameEn);

  String get description => AppLang.t(descriptionVi, descriptionEn);

  List<String> get lifestyle => AppLang.list(lifestyleVi, lifestyleEn);

  List<String> get care => AppLang.list(careVi, careEn);

  String get seeDoctor => AppLang.t(seeDoctorVi, seeDoctorEn);

  static const List<SkinCondition> all = [
    SkinCondition(
      classId: 0,
      nameVi: 'Da sạm',
      nameEn: 'Dull skin',
      color: Color(0xFF92400E),
      descriptionVi:
          'Một số vùng da tối màu hơn xung quanh, khiến gương mặt trông mệt '
          'và kém tươi. Thường do nắng, thiếu ngủ hoặc da thiếu ẩm lâu ngày.',
      descriptionEn:
          'Some areas of skin look darker than the skin around them, making '
          'your face look tired and less fresh. Often caused by sun, lack of '
          'sleep or long-term dryness.',
      lifestyleVi: [
        'Ngủ đủ 7–8 tiếng và cố định giờ đi ngủ: da tái tạo mạnh nhất vào ban đêm.',
        'Uống đủ nước, thêm rau xanh và trái cây giàu vitamin C (cam, ổi, kiwi) vào bữa ăn.',
        'Che chắn khi ra đường từ 10h đến 15h: mũ rộng vành, khẩu trang, áo chống nắng.',
      ],
      lifestyleEn: [
        'Get 7–8 hours of sleep and keep a regular bedtime: skin renews itself most at night.',
        'Drink enough water and add leafy greens and vitamin C-rich fruit (oranges, guava, kiwi) to your meals.',
        'Cover up when outdoors between 10 am and 3 pm: a wide-brimmed hat, a face mask, sun-protective clothing.',
      ],
      careVi: [
        'Thoa kem chống nắng SPF 30+ mỗi sáng, kể cả ngày râm, và thoa lại sau 2–3 giờ khi ở ngoài trời.',
        'Làm sạch dịu nhẹ, dưỡng ẩm đều đặn; tránh chà xát hay tẩy da chết quá tay.',
        'Cân nhắc sản phẩm có vitamin C hoặc niacinamide để da đều màu hơn theo thời gian.',
      ],
      careEn: [
        'Apply SPF 30+ sunscreen every morning, even on cloudy days, and reapply every 2–3 hours when outdoors.',
        'Cleanse gently and moisturize regularly; avoid scrubbing or over-exfoliating.',
        'Consider products with vitamin C or niacinamide to even out skin tone over time.',
      ],
      seeDoctorVi:
          'Nếu vùng sạm lan rộng nhanh, kèm ngứa, bong tróc hoặc không cải thiện '
          'sau 2–3 tháng chăm sóc đều đặn.',
      seeDoctorEn:
          'If the dull areas spread quickly, itch or peel, or do not improve '
          'after 2–3 months of regular care.',
    ),
    SkinCondition(
      classId: 1,
      nameVi: 'Đồi mồi',
      nameEn: 'Age spots',
      color: Color(0xFF059669),
      descriptionVi:
          'Những đốm nâu phẳng, thường gặp ở vùng da phơi nắng nhiều năm như '
          'má, trán, mu bàn tay.',
      descriptionEn:
          'Flat brown spots, usually on skin exposed to the sun for many years, '
          'such as the cheeks, forehead and backs of the hands.',
      lifestyleVi: [
        'Hạn chế phơi nắng trực tiếp, nhất là buổi trưa; đi xe máy nên mặc áo dài tay và đeo găng.',
        'Ăn nhiều thực phẩm chống oxy hoá: cà chua, cà rốt, trà xanh, các loại hạt.',
        'Không hút thuốc: khói thuốc làm da lão hoá và xuất hiện đốm sớm hơn.',
      ],
      lifestyleEn: [
        'Limit direct sun exposure, especially around midday; wear long sleeves and gloves when riding a motorbike.',
        'Eat plenty of antioxidant-rich foods: tomatoes, carrots, green tea, nuts and seeds.',
        "Don't smoke: smoking makes skin age and spots appear sooner.",
      ],
      careVi: [
        'Chống nắng hằng ngày là cách tốt nhất để đốm không đậm thêm và không xuất hiện đốm mới.',
        'Dưỡng ẩm đầy đủ để hàng rào bảo vệ da khoẻ mạnh.',
        'Chụp lại bằng Clever Skincare mỗi tháng để theo dõi kích thước và màu của đốm.',
      ],
      careEn: [
        'Daily sunscreen is the best way to keep spots from darkening and new ones from appearing.',
        'Moisturize well to keep your skin barrier healthy.',
        'Take a new photo with Clever Skincare every month to track the size and color of the spots.',
      ],
      seeDoctorVi:
          'Đi khám sớm nếu đốm to lên nhanh, bờ nham nhở, nhiều màu, ngứa hoặc '
          'chảy máu: đây là dấu hiệu cần bác sĩ kiểm tra trực tiếp.',
      seeDoctorEn:
          'See a doctor soon if a spot grows quickly, has ragged edges or '
          'several colors, itches or bleeds: these signs need a doctor to '
          'check in person.',
    ),
    SkinCondition(
      classId: 2,
      nameVi: 'Lão hóa',
      nameEn: 'Aging',
      color: Color(0xFF7C3AED),
      descriptionVi:
          'Nếp nhăn, rãnh mảnh và da kém săn chắc. Đây là quá trình tự nhiên '
          'nhưng nắng, thiếu ngủ và căng thẳng khiến nó đến sớm hơn.',
      descriptionEn:
          'Wrinkles, fine lines and less firm skin. This is a natural process, '
          'but sun, lack of sleep and stress make it happen sooner.',
      lifestyleVi: [
        'Ngủ đủ giấc và nằm ngửa khi có thể để giảm nếp gấp trên mặt.',
        'Ăn đủ đạm (cá, trứng, đậu) và chất béo tốt (cá hồi, bơ, hạt) để da có nguyên liệu tái tạo.',
        'Vận động 30 phút mỗi ngày, hạn chế đường, rượu bia và thuốc lá.',
      ],
      lifestyleEn: [
        'Get enough sleep and sleep on your back when you can to reduce creases on your face.',
        'Eat enough protein (fish, eggs, beans) and healthy fats (salmon, avocado, nuts) to give your skin what it needs to renew.',
        'Move for 30 minutes a day, and cut back on sugar, alcohol and tobacco.',
      ],
      careVi: [
        'Chống nắng mỗi ngày: phần lớn dấu hiệu lão hoá sớm trên mặt đến từ ánh nắng.',
        'Dưỡng ẩm sáng và tối; da đủ ẩm trông căng và mịn hơn rõ rệt.',
        'Có thể bắt đầu retinol nồng độ thấp vào buổi tối, 2–3 lần mỗi tuần rồi tăng dần.',
      ],
      careEn: [
        'Wear sunscreen every day: most signs of early aging on the face come from sunlight.',
        'Moisturize morning and night; well-hydrated skin looks noticeably plumper and smoother.',
        'You can start a low-strength retinol in the evening, 2–3 times a week, then build up gradually.',
      ],
      seeDoctorVi:
          'Nếu muốn các phương pháp chuyên sâu (laser, tiêm, peel), hãy tìm bác '
          'sĩ da liễu tại cơ sở được cấp phép.',
      seeDoctorEn:
          'If you want in-depth treatments (laser, injections, peels), see a '
          'dermatologist at a licensed clinic.',
    ),
    SkinCondition(
      classId: 3,
      nameVi: 'Lỗ chân lông to',
      nameEn: 'Enlarged pores',
      color: Color(0xFF2563EB),
      descriptionVi:
          'Lỗ chân lông giãn rộng, dễ thấy ở mũi, trán, cằm. Thường đi kèm da '
          'tiết nhiều dầu hoặc bít tắc lâu ngày.',
      descriptionEn:
          'Widened pores that are easy to see on the nose, forehead and chin. '
          'Often linked to oily skin or long-term clogging.',
      lifestyleVi: [
        'Giảm đồ chiên rán, đồ ngọt và sữa nếu bạn thấy da đổ dầu nhiều hơn sau khi ăn.',
        'Thay vỏ gối 2 lần mỗi tuần, lau màn hình điện thoại thường xuyên.',
        'Hạn chế chạm tay lên mặt trong ngày.',
      ],
      lifestyleEn: [
        'Cut back on fried food, sweets and dairy if you notice your skin gets oilier after eating them.',
        'Change your pillowcase twice a week and wipe your phone screen often.',
        'Try not to touch your face during the day.',
      ],
      careVi: [
        'Rửa mặt dịu nhẹ sáng và tối; tẩy trang kỹ nếu có trang điểm hoặc kem chống nắng.',
        'Chọn sản phẩm ghi "non-comedogenic" (không gây bít tắc).',
        'BHA (salicylic acid) 2–3 lần mỗi tuần giúp làm sạch sâu trong lỗ chân lông; tuyệt đối không tự nặn.',
      ],
      careEn: [
        'Wash your face gently morning and night; remove makeup or sunscreen thoroughly.',
        'Choose products labeled "non-comedogenic" (won\'t clog pores).',
        'BHA (salicylic acid) 2–3 times a week helps clean deep inside pores; never squeeze them yourself.',
      ],
      seeDoctorVi:
          'Nếu kèm mụn viêm nhiều hoặc da quá nhờn dù đã chăm sóc đúng cách vài tháng.',
      seeDoctorEn:
          'If you also have a lot of inflamed acne, or your skin stays very '
          'oily after a few months of proper care.',
    ),
    SkinCondition(
      classId: 4,
      nameVi: 'Mao mạch',
      nameEn: 'Visible capillaries',
      color: Color(0xFFDB2777),
      descriptionVi:
          'Các mạch máu nhỏ giãn ra, lộ rõ thành tia đỏ dưới da, hay gặp ở '
          'cánh mũi và gò má. Da vùng này thường nhạy cảm.',
      descriptionEn:
          'Small blood vessels that have widened and show as red lines under '
          'the skin, often on the sides of the nose and the cheeks. The skin '
          'there is usually sensitive.',
      lifestyleVi: [
        'Tránh thay đổi nhiệt độ đột ngột: phòng lạnh ra nắng gắt, xông hơi, tắm nước quá nóng.',
        'Hạn chế rượu bia, đồ cay nóng: những thứ dễ làm mặt đỏ bừng.',
        'Giữ tinh thần thư giãn; căng thẳng kéo dài làm da dễ đỏ hơn.',
      ],
      lifestyleEn: [
        'Avoid sudden temperature changes: going from air conditioning into harsh sun, saunas, very hot showers.',
        'Cut back on alcohol and spicy food, which easily make your face flush.',
        'Try to stay relaxed; long-term stress makes skin redden more easily.',
      ],
      careVi: [
        'Rửa mặt bằng nước mát hoặc ấm, thấm khô nhẹ, không chà khăn.',
        'Chọn sản phẩm dịu nhẹ, không hương liệu, không cồn; tạm ngưng tẩy da chết mạnh.',
        'Chống nắng mỗi ngày, ưu tiên kem chống nắng dành cho da nhạy cảm.',
      ],
      careEn: [
        'Wash your face with cool or lukewarm water and pat dry gently; don\'t rub with a towel.',
        'Choose gentle, fragrance-free, alcohol-free products; pause strong exfoliants for now.',
        'Wear sunscreen every day, preferably one made for sensitive skin.',
      ],
      seeDoctorVi:
          'Mao mạch đã giãn khó tự mất đi; nếu muốn cải thiện rõ, bác sĩ da liễu '
          'có thể tư vấn phương pháp phù hợp.',
      seeDoctorEn:
          'Widened capillaries rarely go away on their own; if you want a '
          'clear improvement, a dermatologist can advise on a suitable '
          'treatment.',
    ),
    SkinCondition(
      classId: 5,
      nameVi: 'Mụn trứng cá',
      nameEn: 'Acne',
      color: Color(0xFFDC2626),
      descriptionVi:
          'Mụn đầu trắng, đầu đen hoặc mụn viêm sưng đỏ, xuất hiện khi lỗ chân '
          'lông bị bít tắc bởi dầu và tế bào chết.',
      descriptionEn:
          'Whiteheads, blackheads or red, swollen pimples that appear when '
          'pores get clogged with oil and dead skin cells.',
      lifestyleVi: [
        'Ngủ trước 23h và giảm căng thẳng: thức khuya là "chất xúc tác" quen thuộc của mụn.',
        'Hạn chế đồ ngọt, trà sữa, đồ chiên; uống đủ nước và ăn nhiều rau.',
        'Giữ mọi thứ chạm vào mặt luôn sạch: vỏ gối, khẩu trang, điện thoại, cọ trang điểm.',
      ],
      lifestyleEn: [
        'Go to bed before 11 pm and reduce stress: staying up late is a common acne trigger.',
        'Cut back on sweets, milk tea and fried food; drink enough water and eat plenty of vegetables.',
        'Keep everything that touches your face clean: pillowcases, face masks, your phone, makeup brushes.',
      ],
      careVi: [
        'Rửa mặt 2 lần mỗi ngày với sữa rửa mặt dịu nhẹ; không chà mạnh, không nặn mụn.',
        'Dùng sản phẩm chứa salicylic acid hoặc benzoyl peroxide cho vùng mụn, bắt đầu từ nồng độ thấp.',
        'Vẫn dưỡng ẩm và chống nắng bằng sản phẩm mỏng nhẹ, không gây bít tắc.',
      ],
      careEn: [
        'Wash your face twice a day with a gentle cleanser; don\'t scrub hard or pick at pimples.',
        'Use a product with salicylic acid or benzoyl peroxide on acne areas, starting with a low strength.',
        'Keep moisturizing and wearing sunscreen with light, non-clogging products.',
      ],
      seeDoctorVi:
          'Nếu mụn viêm sưng đau, mụn bọc, để lại sẹo, hoặc không đỡ sau 6–8 '
          'tuần tự chăm sóc.',
      seeDoctorEn:
          'If pimples are swollen and painful, you have cystic acne or '
          'scarring, or it does not improve after 6–8 weeks of self-care.',
    ),
    SkinCondition(
      classId: 6,
      nameVi: 'Nám',
      nameEn: 'Melasma',
      color: Color(0xFF0E7490),
      descriptionVi:
          'Mảng nâu loang, thường đối xứng hai bên má, trán. Nắng, nội tiết và '
          'nhiệt là những yếu tố khiến nám đậm lên.',
      descriptionEn:
          'Blotchy brown patches, usually symmetrical on both cheeks and the '
          'forehead. Sun, hormones and heat can make melasma darker.',
      lifestyleVi: [
        'Tránh nắng và cả nhiệt: hạn chế đứng bếp, xông hơi lâu vì nhiệt cũng làm nám đậm hơn.',
        'Ngủ đủ, giữ tinh thần thoải mái; nội tiết ổn định giúp nám dễ kiểm soát hơn.',
        'Ăn nhiều rau củ quả tươi, hạn chế thức ăn chế biến sẵn.',
      ],
      lifestyleEn: [
        'Avoid both sun and heat: limit long stretches over a hot stove or in saunas, since heat also darkens melasma.',
        'Get enough sleep and stay relaxed; stable hormones make melasma easier to manage.',
        'Eat plenty of fresh fruit and vegetables and cut back on processed food.',
      ],
      careVi: [
        'Chống nắng nghiêm ngặt mỗi ngày, ưu tiên loại có màu (tinted) để chắn cả ánh sáng nhìn thấy.',
        'Không dùng kem trộn, kem "trắng cấp tốc" hay sản phẩm không rõ nguồn gốc.',
        'Kiên trì: nám cải thiện chậm, thường cần nhiều tháng chăm sóc đều đặn.',
      ],
      careEn: [
        'Be strict about sunscreen every day, preferably a tinted one that also blocks visible light.',
        'Don\'t use mixed creams, "instant whitening" creams or products of unknown origin.',
        'Be patient: melasma improves slowly and often takes months of regular care.',
      ],
      seeDoctorVi:
          'Nên khám da liễu để xác định đúng loại nám và có phác đồ phù hợp, '
          'nhất là khi nám xuất hiện trong thai kỳ hoặc khi dùng thuốc nội tiết.',
      seeDoctorEn:
          'See a dermatologist to identify the type of melasma and get a '
          'suitable treatment plan, especially if it appears during pregnancy '
          'or while taking hormonal medication.',
    ),
    SkinCondition(
      classId: 7,
      nameVi: 'Tàn nhang',
      nameEn: 'Freckles',
      color: Color(0xFFEA580C),
      descriptionVi:
          'Những đốm nâu nhỏ li ti, đậm hơn vào mùa nắng. Tàn nhang lành tính '
          'và nhiều người coi đó là nét riêng.',
      descriptionEn:
          'Tiny brown spots that get darker in sunny seasons. Freckles are '
          'harmless, and many people see them as part of their look.',
      lifestyleVi: [
        'Đội mũ rộng vành, đeo kính râm khi ra ngoài; tránh nắng gắt buổi trưa.',
        'Bổ sung trái cây, rau củ nhiều màu sắc giàu chất chống oxy hoá.',
        'Tàn nhang là đặc điểm tự nhiên: chăm sóc để da khoẻ, không cần quá lo lắng.',
      ],
      lifestyleEn: [
        'Wear a wide-brimmed hat and sunglasses when outdoors; avoid harsh midday sun.',
        'Eat colorful fruit and vegetables rich in antioxidants.',
        'Freckles are a natural trait: care for healthy skin and don\'t worry too much.',
      ],
      careVi: [
        'Chống nắng mỗi ngày để đốm không đậm thêm.',
        'Vitamin C buổi sáng giúp da sáng và đều màu hơn.',
        'Dưỡng ẩm đủ để da luôn mịn và khoẻ.',
      ],
      careEn: [
        'Wear sunscreen every day to keep the spots from getting darker.',
        'Vitamin C in the morning helps skin look brighter and more even.',
        'Moisturize enough to keep your skin smooth and healthy.',
      ],
      seeDoctorVi:
          'Nếu một đốm khác hẳn các đốm còn lại, to lên nhanh hoặc đổi màu, hãy '
          'đi khám để kiểm tra.',
      seeDoctorEn:
          'If one spot looks clearly different from the others, grows quickly '
          'or changes color, see a doctor to have it checked.',
    ),
  ];

  static SkinCondition? byId(int classId) {
    if (classId < 0 || classId >= all.length) return null;
    return all[classId];
  }

  static Color colorFor(int classId) =>
      byId(classId)?.color ?? const Color(0xFF6B7280);

  static String nameFor(int classId, {String fallback = ''}) =>
      byId(classId)?.name ??
      (fallback.isEmpty ? AppLang.t('Khác', 'Other') : fallback);
}

/// Xếp loại điểm da để hiển thị.
///
/// Máy chủ chỉ cho 100 điểm khi không phát hiện vấn đề nào; có vấn đề thì tối
/// đa 59 (xem skin_score trong server/api_server.py). Mức "Khá" vẫn giữ cho các
/// kết quả cũ trong lịch sử được chấm theo thang trước đây.
class ScoreGrade {
  final String labelVi;
  final String labelEn;
  final Color color;

  const ScoreGrade(this.labelVi, this.labelEn, this.color);

  String get label => AppLang.t(labelVi, labelEn);

  static ScoreGrade of(int score) {
    // Cùng bảng màu với app_theme.dart, đều đạt tương phản AA trên nền trắng.
    if (score >= 80) {
      return const ScoreGrade('Tốt', 'Good', Color(0xFF4F7560));
    }
    if (score >= 60) {
      return const ScoreGrade('Khá', 'Fair', Color(0xFF3E6E7A));
    }
    if (score >= 40) {
      return const ScoreGrade('Trung bình', 'Average', Color(0xFF9A6214));
    }
    return const ScoreGrade('Cần chăm sóc', 'Needs care', Color(0xFFB3402F));
  }
}
