import 'package:flutter/foundation.dart';

/// Cấu hình ứng dụng, truyền vào lúc build bằng `--dart-define`.
///
/// Bản phát hành (máy chủ công ty, xem docs/TRIEN_KHAI_A_Z.md):
///   flutter build appbundle --dart-define=API_BASE_URL=https://clever-skincare.iclever.vn
class AppConfig {
  AppConfig._();

  static const String appName = 'Clever Skincare';
  static const String companyName = 'Công ty Cổ phần iClever';
  static const String companyWebsite = 'iclever.vn';

  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Máy chủ chính thức của công ty, dùng cho bản phát hành khi build không
  /// truyền `API_BASE_URL`.
  static const String productionApiBaseUrl =
      'https://clever-skincare.iclever.vn';

  /// Địa chỉ máy chủ phân tích.
  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) {
      return _envApiBaseUrl.replaceAll(RegExp(r'/+$'), '');
    }
    // Bản phát hành không bao giờ tự trỏ về máy của lập trình viên.
    if (kReleaseMode) return productionApiBaseUrl;
    // Máy ảo Android truy cập máy tính chủ qua 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }

  /// OAuth client "Web application" trên Google Cloud (project clever-skincare),
  /// dùng làm serverClientId để Google cấp ID token cho máy chủ. Không phải bí
  /// mật. Truyền GOOGLE_SERVER_CLIENT_ID= (rỗng) lúc build để ẩn nút Google.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '939603821185-0llv2uesmkqrt46m4gge0evn6njvj3v7.apps.googleusercontent.com',
  );

  /// OAuth client iOS (chỉ cần khi build iOS).
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  /// Phiên bản hiển thị, gửi kèm khi kích hoạt license. Giữ khớp pubspec.yaml.
  static const String appVersion = '1.0.5';

  /// License iClever (license.iclever.vn, xem license_api/license-api-guide.vi.md).
  /// Slug app trên CMS (License Keys → Sản phẩm & Bảng giá).
  static const String licenseProductId = String.fromEnvironment(
    'LICENSE_PRODUCT_ID',
    defaultValue: 'clever-skincare',
  );

  /// Public key Ed25519 của app (DER SPKI Base64), lấy trên CMS sau khi app
  /// được duyệt. Không phải bí mật. Để trống thì app không bật license.
  static const String licensePublicKey = String.fromEnvironment(
    'LICENSE_PUBLIC_KEY',
  );

  static const String licenseServerUrl = String.fromEnvironment(
    'LICENSE_SERVER_URL',
    defaultValue: 'https://license.iclever.vn',
  );

  /// Nơi người dùng liên hệ mua key.
  static const String licenseContactUrl = 'https://iclever.vn/#contact';

  static bool get licenseEnabled =>
      licenseProductId.isNotEmpty && licensePublicKey.isNotEmpty;

  /// Thời gian chờ tối đa cho một lần phân tích.
  static const Duration analyzeTimeout = Duration(seconds: 60);

  /// Cạnh dài nhất của ảnh gửi đi. Mô hình chạy ở 640px nên 1280 là đủ.
  static const double maxImageSide = 1280;
}
