import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../app_config.dart';
import '../l10n/l10n.dart';

/// Lỗi license, kèm thông báo cho người dùng.
class LicenseException implements Exception {
  /// Mã máy đọc được: TRIAL_ALREADY_USED, TRIAL_DISABLED, invalid_key,
  /// network, timeout, invalid_response, not_configured...
  final String code;
  final String message;

  const LicenseException(this.code, this.message);

  @override
  String toString() => 'LicenseException($code)';
}

/// Giấy phép đã kiểm chữ ký, lấy từ payloadJson do license server ký.
class Entitlement {
  /// Đúng chuỗi payloadJson server trả về: chữ ký tính trên byte UTF-8 của nó.
  final String payloadJson;
  final String signature;
  final String productId;
  final String key;
  final String hwid;
  final String? nonce;
  final String planType;
  final String planLabel;
  final DateTime issuedAt;

  /// null: không hết hạn (lifetime).
  final DateTime? expiresAt;
  final double graceHours;

  const Entitlement({
    required this.payloadJson,
    required this.signature,
    required this.productId,
    required this.key,
    required this.hwid,
    required this.nonce,
    required this.planType,
    required this.planLabel,
    required this.issuedAt,
    required this.expiresAt,
    required this.graceHours,
  });

  bool get isTrial => planType == 'trial';

  /// Key che bớt để hiển thị, ví dụ CLEV-••••-7K2Q.
  String get maskedKey {
    if (key.length <= 8) return key;
    return '${key.substring(0, 4)}-••••-${key.substring(key.length - 4)}';
  }

  /// Header gửi kèm /analyze để máy chủ phân tích tự kiểm chữ ký.
  Map<String, String> get requestHeaders => {
    'X-License-Payload': base64Encode(utf8.encode(payloadJson)),
    'X-License-Signature': signature,
  };
}

enum LicenseStatus {
  /// Bản build không cấu hình license: không chặn gì.
  disabled,

  /// Chưa dùng thử, chưa có key.
  none,

  /// Giấy phép còn hạn và còn trong thời gian ân hạn offline.
  active,

  /// Còn hạn nhưng quá thời gian ân hạn: cần mạng để làm mới.
  needsRefresh,

  /// Hết hạn hoặc bị thu hồi.
  expired,
}

/// Kiểm chữ ký và nội dung giấy phép (mục 6 của tài liệu license iClever).
class EntitlementVerifier {
  EntitlementVerifier(String publicKeySpkiBase64)
    : _publicKey = _rawEd25519Key(publicKeySpkiBase64);

  final List<int> _publicKey;

  /// Tiền tố DER SubjectPublicKeyInfo của khoá Ed25519 (OID 1.3.101.112).
  static const _spkiPrefix = [
    0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, //
    0x70, 0x03, 0x21, 0x00,
  ];

  static List<int> _rawEd25519Key(String base64Key) {
    final bytes = base64Decode(base64Key.trim());
    // CMS/license server hiển thị khoá Ed25519 32 byte thô (44 ký tự Base64);
    // tài liệu ghi DER SPKI (60 ký tự). Nhận cả hai.
    if (bytes.length == 32) return bytes;
    if (bytes.length == 44 &&
        listEquals(bytes.sublist(0, 12), _spkiPrefix.toList())) {
      return bytes.sublist(12);
    }
    throw const FormatException('LICENSE_PUBLIC_KEY không phải khoá Ed25519');
  }

  static DateTime? _parseTime(Object? v) {
    if (v == null || v == '') return null;
    if (v is num) {
      final ms = v > 1e11 ? v.toInt() : (v * 1000).toInt();
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    }
    if (v is String) return DateTime.parse(v).toUtc();
    throw const FormatException('thời gian không hợp lệ');
  }

  /// Trả giấy phép nếu chữ ký đúng và đúng app, đúng thiết bị (và đúng nonce
  /// nếu có). Không kiểm hạn: việc đó do [LicenseService.statusAt].
  Future<Entitlement?> verify({
    required String payloadJson,
    required String signature,
    required String productId,
    required String hwid,
    String? expectedNonce,
  }) async {
    try {
      final ok = await Ed25519().verify(
        utf8.encode(payloadJson),
        signature: Signature(
          base64Decode(signature),
          publicKey: SimplePublicKey(_publicKey, type: KeyPairType.ed25519),
        ),
      );
      if (!ok) return null;

      final p = jsonDecode(payloadJson);
      if (p is! Map) return null;
      if (p['productId'] != productId || p['hwid'] != hwid) return null;
      final nonce = p['nonce'] is String ? p['nonce'] as String : null;
      if (expectedNonce != null && nonce != expectedNonce) return null;

      final issuedAt = _parseTime(p['issuedAt']);
      if (issuedAt == null) return null;
      final grace = p['graceHours'];
      return Entitlement(
        payloadJson: payloadJson,
        signature: signature,
        productId: productId,
        key: p['key'] is String ? p['key'] as String : '',
        hwid: hwid,
        nonce: nonce,
        planType: p['planType'] is String ? p['planType'] as String : '',
        planLabel: p['planLabel'] is String ? p['planLabel'] as String : '',
        issuedAt: issuedAt,
        expiresAt: _parseTime(p['expiresAt']),
        graceHours: grace is num && grace > 0 ? grace.toDouble() : 72,
      );
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }
}

/// License iClever cho Clever Skincare: dùng thử theo thiết bị, kích hoạt key,
/// heartbeat. Máy chủ phân tích kiểm lại chữ ký nên sửa app không mở được quyền.
class LicenseService extends ChangeNotifier {
  LicenseService({
    required SharedPreferences storage,
    http.Client? client,
    String? baseUrl,
    String? productId,
    String? publicKey,
    DateTime Function()? clock,
  }) : _storage = storage,
       _client = client ?? http.Client(),
       _baseUrl = (baseUrl ?? AppConfig.licenseServerUrl).replaceAll(
         RegExp(r'/+$'),
         '',
       ),
       _productId = productId ?? AppConfig.licenseProductId,
       _clock = clock ?? DateTime.now {
    final key = publicKey ?? AppConfig.licensePublicKey;
    if (_productId.isNotEmpty && key.isNotEmpty) {
      try {
        _verifier = EntitlementVerifier(key);
      } on FormatException catch (e) {
        debugPrint('License tắt: $e');
      }
    }
  }

  static const _kHwid = 'license_hwid';
  static const _kPayload = 'license_payload_json';
  static const _kSignature = 'license_signature';
  static const _kSession = 'license_session_token';
  static const _kLastSeen = 'license_last_seen_ms';
  static const _timeout = Duration(seconds: 20);

  /// Đồng hồ máy lùi quá mức này so với lần dùng trước thì coi là chỉnh giờ.
  static const _rollbackTolerance = Duration(minutes: 10);

  final SharedPreferences _storage;
  final http.Client _client;
  final String _baseUrl;
  final String _productId;
  final DateTime Function() _clock;
  EntitlementVerifier? _verifier;

  Entitlement? _entitlement;
  bool _revoked = false;
  bool _busy = false;
  bool _loaded = false;

  bool get enabled => _verifier != null;
  bool get busy => _busy;
  bool get loaded => _loaded;
  Entitlement? get entitlement => _entitlement;

  LicenseStatus get status => statusAt(_clock().toUtc());

  LicenseStatus statusAt(DateTime now) {
    if (!enabled) return LicenseStatus.disabled;
    final e = _entitlement;
    if (e == null) {
      return _revoked ? LicenseStatus.expired : LicenseStatus.none;
    }
    if (e.expiresAt != null && !e.expiresAt!.isAfter(now)) {
      return LicenseStatus.expired;
    }
    final lastSeen = _storage.getInt(_kLastSeen);
    final rolledBack =
        lastSeen != null &&
        now.isBefore(
          DateTime.fromMillisecondsSinceEpoch(
            lastSeen,
            isUtc: true,
          ).subtract(_rollbackTolerance),
        );
    final graceEnd = e.issuedAt.add(
      Duration(minutes: (e.graceHours * 60).round()),
    );
    if (rolledBack || now.isAfter(graceEnd) || now.isBefore(e.issuedAt)) {
      return LicenseStatus.needsRefresh;
    }
    return LicenseStatus.active;
  }

  /// Được phân tích ngay (app tắt license hoặc giấy phép đang hợp lệ).
  bool get canAnalyze =>
      status == LicenseStatus.disabled || status == LicenseStatus.active;

  /// Header gửi kèm /analyze, rỗng nếu không có giấy phép.
  Map<String, String> get requestHeaders =>
      enabled ? (_entitlement?.requestHeaders ?? const {}) : const {};

  /// Mã thiết bị ngẫu nhiên, tạo một lần và giữ trong bộ nhớ của app.
  String get hwid {
    var id = _storage.getString(_kHwid);
    if (id == null || id.isEmpty) {
      final rnd = Random.secure();
      id = List.generate(
        16,
        (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      _storage.setString(_kHwid, id);
    }
    return id;
  }

  /// Đọc giấy phép đã lưu (kiểm lại chữ ký), rồi làm mới nếu có mạng.
  Future<void> load() async {
    if (!enabled) {
      _loaded = true;
      notifyListeners();
      return;
    }
    final payload = _storage.getString(_kPayload);
    final signature = _storage.getString(_kSignature);
    if (payload != null && signature != null) {
      _entitlement = await _verifier!.verify(
        payloadJson: payload,
        signature: signature,
        productId: _productId,
        hwid: hwid,
      );
      if (_entitlement == null) await _clear();
    }
    _loaded = true;
    _touchClock();
    notifyListeners();
    if (_storage.getString(_kSession) != null) {
      unawaited(refresh().catchError((_) {}));
    }
  }

  /// Dùng thử miễn phí (một lần cho mỗi thiết bị).
  Future<void> startTrial() => _obtain('/api/v1/client/activate-trial', {});

  /// Kích hoạt key mua từ iClever.
  Future<void> activateKey(String key) {
    final k = key.trim().toUpperCase();
    if (k.isEmpty) {
      throw LicenseException(
        'invalid_key',
        AppLang.t('Hãy nhập key.', 'Please enter a key.'),
      );
    }
    return _obtain('/api/v1/client/activate-key', {'key': k});
  }

  /// Heartbeat: nhận giấy phép và phiên mới. Lỗi mạng giữ nguyên giấy phép cũ.
  Future<void> refresh() async {
    final session = _storage.getString(_kSession);
    if (!enabled || session == null) return;
    try {
      await _obtain('/api/v1/client/heartbeat', {}, session: session);
    } on LicenseException catch (e) {
      if (e.code == 'unauthorized' || e.code == 'forbidden') {
        // Phiên hết hạn/bị thu hồi: giấy phép cũ chỉ còn dùng tới hết ân hạn.
        await _storage.remove(_kSession);
        if (e.code == 'forbidden') {
          _revoked = true;
          _entitlement = null;
          await _clear();
        }
        notifyListeners();
      }
      rethrow;
    }
  }

  /// Máy chủ phân tích báo giấy phép không dùng được: thử làm mới một lần.
  Future<void> onRejectedByServer() async {
    try {
      await refresh();
    } on LicenseException {
      // Giữ trạng thái hiện có; màn hình license sẽ hiện cho người dùng.
    }
  }

  Future<void> _obtain(
    String path,
    Map<String, Object?> extra, {
    String? session,
  }) async {
    if (!enabled) {
      throw LicenseException(
        'not_configured',
        AppLang.t(
          'Chức năng bản quyền chưa được cấu hình.',
          'Licensing is not set up.',
        ),
      );
    }
    final nonce = _newNonce();
    final body = {
      'productId': _productId,
      'hwid': hwid,
      'deviceName': _deviceName,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'appVersion': AppConfig.appVersion,
      'nonce': nonce,
      ...extra,
    };

    _busy = true;
    notifyListeners();
    try {
      final http.Response r;
      try {
        r = await _client
            .post(
              Uri.parse('$_baseUrl$path'),
              headers: {
                'Content-Type': 'application/json',
                if (session != null) 'Authorization': 'Bearer $session',
              },
              body: jsonEncode(body),
            )
            .timeout(_timeout);
      } on TimeoutException {
        throw LicenseException('timeout', _msgNetwork());
      } catch (e) {
        debugPrint('License: lỗi mạng $e');
        throw LicenseException('network', _msgNetwork());
      }

      Map? data;
      try {
        final decoded = jsonDecode(utf8.decode(r.bodyBytes));
        if (decoded is Map) data = decoded;
      } on FormatException {
        data = null;
      }

      if (r.statusCode != 200 || data == null || data['success'] != true) {
        throw _errorFor(r.statusCode, data);
      }

      final payloadJson = data['payloadJson'];
      final signature = data['signature'];
      if (payloadJson is! String || signature is! String) {
        throw LicenseException('invalid_response', _msgInvalid());
      }
      final ent = await _verifier!.verify(
        payloadJson: payloadJson,
        signature: signature,
        productId: _productId,
        hwid: hwid,
        expectedNonce: nonce,
      );
      if (ent == null) {
        throw LicenseException('invalid_response', _msgInvalid());
      }

      _entitlement = ent;
      _revoked = false;
      await _storage.setString(_kPayload, payloadJson);
      await _storage.setString(_kSignature, signature);
      final token = data['sessionToken'];
      if (token is String && token.isNotEmpty) {
        await _storage.setString(_kSession, token);
      }
      _touchClock();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  LicenseException _errorFor(int status, Map? data) {
    final code = data?['code'];
    if (code == 'TRIAL_ALREADY_USED') {
      return LicenseException(
        code,
        AppLang.t(
          'Máy này đã dùng thử rồi. Hãy nhập key để tiếp tục dùng.',
          'This device has already used its free trial. Enter a key to continue.',
        ),
      );
    }
    if (code == 'TRIAL_DISABLED') {
      return LicenseException(
        code,
        AppLang.t(
          'Hiện chưa mở dùng thử. Hãy nhập key để dùng.',
          'The free trial is not available right now. Enter a key to continue.',
        ),
      );
    }
    final serverMessage = data?['message'];
    final detail = serverMessage is String && serverMessage.isNotEmpty
        ? serverMessage
        : null;
    switch (status) {
      case 401:
        return LicenseException(
          'unauthorized',
          AppLang.t(
            'Phiên bản quyền đã hết hạn. Hãy kích hoạt lại.',
            'Your license session has expired. Please activate again.',
          ),
        );
      case 400:
      case 403:
      case 404:
      case 409:
        return LicenseException(
          status == 403 ? 'forbidden' : 'invalid_key',
          detail ??
              AppLang.t(
                'Key không hợp lệ, đã hết hạn hoặc đã dùng hết số máy.',
                'The key is invalid, expired or already used on too many devices.',
              ),
        );
      case 429:
        return LicenseException(
          'rate_limited',
          AppLang.t(
            'Bạn thao tác quá nhanh. Vui lòng thử lại sau một phút.',
            'Too many attempts. Please try again in a minute.',
          ),
        );
      default:
        return LicenseException(
          'server',
          AppLang.t(
            'Máy chủ bản quyền đang gặp sự cố. Vui lòng thử lại sau.',
            'The license server has a problem. Please try again later.',
          ),
        );
    }
  }

  String _msgNetwork() => AppLang.t(
    'Không kết nối được máy chủ bản quyền. Hãy kiểm tra mạng rồi thử lại.',
    'Can\'t reach the license server. Check your connection and try again.',
  );

  String _msgInvalid() => AppLang.t(
    'Phản hồi của máy chủ bản quyền không hợp lệ.',
    'The license server sent an invalid response.',
  );

  String get _deviceName {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'iPhone';
      case TargetPlatform.android:
        return 'Android';
      default:
        return defaultTargetPlatform.name;
    }
  }

  static String _newNonce() {
    final rnd = Random.secure();
    return base64UrlEncode(
      Uint8List.fromList(List.generate(16, (_) => rnd.nextInt(256))),
    ).replaceAll('=', '');
  }

  /// Ghi mốc thời gian lớn nhất đã thấy để phát hiện chỉnh lùi đồng hồ.
  void _touchClock() {
    final now = _clock().toUtc().millisecondsSinceEpoch;
    final last = _storage.getInt(_kLastSeen) ?? 0;
    if (now > last) _storage.setInt(_kLastSeen, now);
  }

  Future<void> _clear() async {
    await _storage.remove(_kPayload);
    await _storage.remove(_kSignature);
  }

  /// Xoá toàn bộ license trên máy (dùng khi người dùng xoá mọi dữ liệu).
  /// Giữ mã thiết bị để không mở lại dùng thử.
  Future<void> clearAll() async {
    _entitlement = null;
    _revoked = false;
    await _clear();
    await _storage.remove(_kSession);
    notifyListeners();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}
