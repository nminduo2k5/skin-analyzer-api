import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';

/// Cài đặt và hồ sơ người dùng, lưu ngay trên thiết bị.
class AppPrefs extends ChangeNotifier {
  AppPrefs._(this._prefs);

  static const _kConsent = 'consent_accepted_v1';
  static const _kName = 'profile_name';
  static const _kSkinType = 'profile_skin_type';
  static const _kBirthYear = 'profile_birth_year';
  static const _kLocale = 'app_locale';

  static const List<String> skinTypes = [
    'Da thường',
    'Da khô',
    'Da dầu',
    'Da hỗn hợp',
    'Da nhạy cảm',
  ];

  static const List<String> _skinTypesEn = [
    'Normal skin',
    'Dry skin',
    'Oily skin',
    'Combination skin',
    'Sensitive skin',
  ];

  /// Tên loại da để hiển thị. [stored] là giá trị đã lưu (luôn là chuỗi
  /// tiếng Việt trong [skinTypes]); giá trị lạ thì trả nguyên văn.
  static String skinTypeLabel(String stored) {
    if (!AppLang.isEn) return stored;
    final i = skinTypes.indexOf(stored);
    return i < 0 ? stored : _skinTypesEn[i];
  }

  final SharedPreferences _prefs;

  static Future<AppPrefs> load() async {
    return AppPrefs._(await SharedPreferences.getInstance());
  }

  /// Người dùng đã đồng ý gửi ảnh lên máy chủ để phân tích.
  bool get consentAccepted => _prefs.getBool(_kConsent) ?? false;

  String get name => _prefs.getString(_kName) ?? '';
  String? get skinType => _prefs.getString(_kSkinType);
  int? get birthYear => _prefs.getInt(_kBirthYear);

  int? get age {
    final year = birthYear;
    if (year == null) return null;
    final age = DateTime.now().year - year;
    return age >= 0 && age < 130 ? age : null;
  }

  /// Ngôn ngữ người dùng chọn: 'vi', 'en', hoặc null = theo ngôn ngữ máy.
  String? get localeCode => _prefs.getString(_kLocale);

  Future<void> setLocaleCode(String? code) async {
    if (code == null) {
      await _prefs.remove(_kLocale);
    } else {
      await _prefs.setString(_kLocale, code);
    }
    notifyListeners();
  }

  Future<void> acceptConsent() async {
    await _prefs.setBool(_kConsent, true);
    notifyListeners();
  }

  Future<void> saveProfile({
    required String name,
    required String? skinType,
    required int? birthYear,
  }) async {
    await _prefs.setString(_kName, name.trim());
    if (skinType == null) {
      await _prefs.remove(_kSkinType);
    } else {
      await _prefs.setString(_kSkinType, skinType);
    }
    if (birthYear == null) {
      await _prefs.remove(_kBirthYear);
    } else {
      await _prefs.setInt(_kBirthYear, birthYear);
    }
    notifyListeners();
  }

  /// Xoá hồ sơ và rút lại sự đồng ý.
  Future<void> reset() async {
    await _prefs.remove(_kConsent);
    await _prefs.remove(_kName);
    await _prefs.remove(_kSkinType);
    await _prefs.remove(_kBirthYear);
    notifyListeners();
  }
}
