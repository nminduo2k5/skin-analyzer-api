import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../app_config.dart';
import '../l10n/l10n.dart';

/// Lỗi khi đăng nhập Google, kèm thông báo cho người dùng.
class GoogleAuthException implements Exception {
  final String message;

  const GoogleAuthException(this.message);

  @override
  String toString() => 'GoogleAuthException($message)';
}

/// Nguồn ID token Google. Máy chủ xác minh token này rồi cấp phiên đăng nhập.
abstract class GoogleIdTokenSource {
  /// Có bật đăng nhập Google trên bản build này không.
  bool get isAvailable;

  /// Mở hộp chọn tài khoản Google. Trả về null khi người dùng huỷ.
  Future<String?> signIn();

  /// Quên tài khoản đã chọn, lần sau sẽ hỏi lại.
  Future<void> signOut();
}

/// Đăng nhập Google qua gói `google_sign_in` (Credential Manager trên Android).
///
/// Cấu hình lúc build (xem docs/DANG_NHAP_GOOGLE.md):
///   --dart-define=GOOGLE_SERVER_CLIENT_ID=(client "Web application")
///   --dart-define=GOOGLE_IOS_CLIENT_ID=(client iOS, chỉ iOS)
class GoogleSignInSource implements GoogleIdTokenSource {
  Future<void>? _init;

  bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool get isAvailable {
    if (kIsWeb || AppConfig.googleServerClientId.isEmpty) return false;
    if (_isIos) return AppConfig.googleIosClientId.isNotEmpty;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  Future<void> _ensureInit() => _init ??= GoogleSignIn.instance.initialize(
    clientId: _isIos ? AppConfig.googleIosClientId : null,
    serverClientId: AppConfig.googleServerClientId,
  );

  @override
  Future<String?> signIn() async {
    if (!isAvailable) {
      throw GoogleAuthException(
        AppLang.t(
          'Đăng nhập bằng Google chưa được bật trên bản này.',
          'Google sign-in isn\'t available in this version.',
        ),
      );
    }
    try {
      await _ensureInit();
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw GoogleAuthException(
          AppLang.t(
            'Google không trả về thông tin đăng nhập. Vui lòng thử lại.',
            'Google didn\'t return sign-in details. Please try again.',
          ),
        );
      }
      return token;
    } on GoogleSignInException catch (e) {
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return null;
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          debugPrint('Google Sign-In cấu hình sai: ${e.code} ${e.description}');
          throw GoogleAuthException(
            AppLang.t(
              'Đăng nhập Google chưa được cấu hình đúng. Vui lòng dùng email '
                  'hoặc liên hệ hỗ trợ.',
              'Google sign-in isn\'t set up correctly. Please use email or '
                  'contact support.',
            ),
          );
        case GoogleSignInExceptionCode.uiUnavailable:
          throw GoogleAuthException(
            AppLang.t(
              'Máy này chưa có tài khoản Google hoặc chưa hỗ trợ đăng nhập '
                  'Google. Vui lòng dùng email.',
              'This phone has no Google account or doesn\'t support Google '
                  'sign-in. Please use email.',
            ),
          );
        default:
          debugPrint('Google Sign-In lỗi: ${e.code} ${e.description}');
          throw GoogleAuthException(
            AppLang.t(
              'Không đăng nhập được bằng Google. Vui lòng thử lại.',
              'Couldn\'t sign in with Google. Please try again.',
            ),
          );
      }
    }
  }

  @override
  Future<void> signOut() async {
    if (_init == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('Google signOut lỗi: $e');
    }
  }
}
