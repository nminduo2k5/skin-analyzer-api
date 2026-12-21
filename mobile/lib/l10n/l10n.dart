import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Lấy chuỗi đã dịch: `context.l10n.someKey`.
extension L10nContext on BuildContext {
  L10n get l10n => L10n.of(this);
}

/// Ngôn ngữ đang hiển thị, cho mã không có BuildContext (dịch vụ, dữ liệu
/// tĩnh như mô tả vấn đề da, sản phẩm). Được cập nhật mỗi khi MaterialApp
/// dựng lại với ngôn ngữ mới (xem `main.dart`).
class AppLang {
  AppLang._();

  static String code = 'vi';

  static bool get isEn => code == 'en';

  /// Chọn chuỗi theo ngôn ngữ hiện tại.
  static String t(String vi, String en) => isEn ? en : vi;

  /// Danh sách theo ngôn ngữ hiện tại.
  static List<String> list(List<String> vi, List<String> en) => isEn ? en : vi;
}
