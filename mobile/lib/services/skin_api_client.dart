import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../app_config.dart';
import '../l10n/l10n.dart';
import '../models/analysis_history.dart';

enum ApiErrorKind {
  notConfigured,
  network,
  timeout,
  server,
  invalidResponse,

  /// Máy chủ yêu cầu license (chưa dùng thử/kích hoạt, hết hạn, cần làm mới).
  license,
}

class ApiException implements Exception {
  final ApiErrorKind kind;

  /// Chi tiết kỹ thuật để ghi log, không hiển thị cho người dùng.
  final String? detail;

  const ApiException(this.kind, [this.detail]);

  /// Thông báo dành cho người dùng cuối.
  String get userMessage {
    switch (kind) {
      case ApiErrorKind.notConfigured:
        return AppLang.t(
          'Dịch vụ phân tích chưa được cấu hình. Vui lòng liên hệ bộ phận hỗ trợ.',
          'Analysis service is not set up. Please contact support.',
        );
      case ApiErrorKind.network:
        return AppLang.t(
          'Không kết nối được máy chủ. Hãy kiểm tra kết nối mạng rồi thử lại.',
          'Can\'t reach the server. Check your connection and try again.',
        );
      case ApiErrorKind.timeout:
        return AppLang.t(
          'Máy chủ phản hồi quá lâu. Vui lòng thử lại sau ít phút.',
          'The server took too long to respond. Please try again in a few minutes.',
        );
      case ApiErrorKind.server:
        return AppLang.t(
          'Máy chủ đang gặp sự cố khi phân tích ảnh. Vui lòng thử lại.',
          'The server had a problem analyzing your photo. Please try again.',
        );
      case ApiErrorKind.invalidResponse:
        return AppLang.t(
          'Kết quả trả về không hợp lệ. Vui lòng thử lại.',
          'The result was invalid. Please try again.',
        );
      case ApiErrorKind.license:
        if (detail == 'license_unavailable') {
          return AppLang.t(
            'Dịch vụ bản quyền chưa sẵn sàng. Vui lòng thử lại sau.',
            'The licensing service is not ready. Please try again later.',
          );
        }
        return AppLang.t(
          'Cần dùng thử hoặc kích hoạt key để phân tích.',
          'Start the free trial or activate a key to analyze.',
        );
    }
  }

  @override
  String toString() =>
      'ApiException(${kind.name}${detail == null ? '' : ': $detail'})';
}

class AnalysisResponse {
  final int score;
  final int totalIssues;
  final List<Detection> detections;

  /// Ảnh JPEG đã vẽ khung vùng phát hiện; null nếu máy chủ không trả về.
  final Uint8List? annotatedImage;

  const AnalysisResponse({
    required this.score,
    required this.totalIssues,
    required this.detections,
    required this.annotatedImage,
  });
}

class SkinApiClient {
  SkinApiClient({
    http.Client? client,
    String? baseUrl,
    Duration? timeout,
    Map<String, String> Function()? licenseHeaders,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
       _timeout = timeout ?? AppConfig.analyzeTimeout,
       _licenseHeaders = licenseHeaders;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  /// Giấy phép gửi kèm /analyze (X-License-Payload, X-License-Signature).
  final Map<String, String> Function()? _licenseHeaders;

  Future<AnalysisResponse> analyze(Uint8List imageBytes) async {
    if (_baseUrl.isEmpty) {
      throw const ApiException(ApiErrorKind.notConfigured);
    }

    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_baseUrl/analyze'),
            headers: {
              'Content-Type': 'application/json',
              ...?_licenseHeaders?.call(),
            },
            body: jsonEncode({'image': base64Encode(imageBytes)}),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorKind.timeout);
    } catch (e) {
      // SocketException, ClientException, lỗi TLS...
      throw ApiException(ApiErrorKind.network, e.toString());
    }

    if (response.statusCode == 403 || response.statusCode == 503) {
      final code = _errorCode(response);
      if (code != null && code.startsWith('license_')) {
        throw ApiException(ApiErrorKind.license, code);
      }
    }
    if (response.statusCode != 200) {
      throw ApiException(ApiErrorKind.server, 'HTTP ${response.statusCode}');
    }

    final Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw ApiException(ApiErrorKind.invalidResponse, e.message);
    }
    if (body is! Map) {
      throw const ApiException(ApiErrorKind.invalidResponse, 'not an object');
    }
    if (body['success'] != true) {
      throw ApiException(ApiErrorKind.server, body['error']?.toString());
    }

    final score = body['score'];
    if (score is! num) {
      throw const ApiException(ApiErrorKind.invalidResponse, 'missing score');
    }
    final detections = Detection.parseList(body['results']);
    final total = body['total_issues'];

    Uint8List? annotated;
    final b64 = body['annotated_image'];
    if (b64 is String && b64.isNotEmpty) {
      try {
        annotated = base64Decode(b64);
      } on FormatException {
        annotated = null;
      }
    }

    return AnalysisResponse(
      score: score.toInt().clamp(0, 100),
      totalIssues: total is num
          ? total.toInt()
          : detections.fold<int>(0, (acc, d) => acc + d.count),
      detections: detections,
      annotatedImage: annotated,
    );
  }

  static String? _errorCode(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final code = body is Map ? body['code'] : null;
      return code is String ? code : null;
    } on FormatException {
      return null;
    }
  }

  void close() => _client.close();
}
