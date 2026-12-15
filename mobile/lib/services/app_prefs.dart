import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cài đặt và hồ sơ người dùng, lưu ngay trên thiết bị.
class AppPrefs extends ChangeNotifier {
  AppPrefs._(this._prefs);

  static const _kConsent = 'consent_accepted_v1';
  static const _kName = 'profile_name';
  static const _kSkinType = 'profile_skin_type';
  static const _kBirthYear = 'profile_birth_year';

  static const List<String> skinTypes = [
    'Da thường',
    'Da khô',
    'Da dầu',
    'Da hỗn hợp',
    'Da nhạy cảm',
  ];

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
