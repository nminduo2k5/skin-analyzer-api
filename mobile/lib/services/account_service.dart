import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../app_config.dart';
import '../l10n/l10n.dart';
import '../models/analysis_history.dart';
import 'app_prefs.dart';
import 'google_auth.dart';
import 'history_repository.dart';

/// Lỗi tài khoản, kèm thông báo đọc được cho người dùng.
class AccountException implements Exception {
  /// Mã lỗi của máy chủ (ví dụ `email_taken`) hoặc `network`, `timeout`...
  final String code;
  final String message;

  const AccountException(this.code, this.message);

  @override
  String toString() => 'AccountException($code)';
}

class AccountUser {
  final String id;
  final String email;
  final String name;
  final String? skinType;
  final int? birthYear;

  /// false: tài khoản chỉ đăng nhập bằng Google, chưa đặt mật khẩu.
  final bool hasPassword;

  const AccountUser({
    required this.id,
    required this.email,
    required this.name,
    this.skinType,
    this.birthYear,
    this.hasPassword = true,
  });

  static AccountUser? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final email = raw['email'];
    if (id is! String || email is! String) return null;
    final year = raw['birth_year'];
    return AccountUser(
      id: id,
      email: email,
      name: raw['name'] is String ? raw['name'] as String : '',
      skinType: raw['skin_type'] is String ? raw['skin_type'] as String : null,
      birthYear: year is num ? year.toInt() : null,
      hasPassword: raw['has_password'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'skin_type': skinType,
    'birth_year': birthYear,
    'has_password': hasPassword,
  };
}

/// Tài khoản (không bắt buộc) để sao lưu và đồng bộ lịch sử giữa các máy.
///
/// Chỉ gửi kết quả phân tích và hồ sơ; ảnh không bao giờ rời khỏi máy.
class AccountService extends ChangeNotifier {
  AccountService({
    required SharedPreferences storage,
    required HistoryRepository history,
    required AppPrefs prefs,
    http.Client? client,
    String? baseUrl,
    GoogleIdTokenSource? google,
  }) : _storage = storage,
       _google = google ?? GoogleSignInSource(),
       _history = history,
       _prefs = prefs,
       _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiBaseUrl {
    _token = storage.getString(_kToken);
    final rawUser = storage.getString(_kUser);
    if (rawUser != null) {
      try {
        _user = AccountUser.tryParse(jsonDecode(rawUser));
      } on FormatException {
        _user = null;
      }
    }
    final last = storage.getInt(_kLastSync);
    _lastSyncAt = last == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(last);
    history.onAdded = (_) => _syncQuietly();
    history.onRemoved = (removed) async {
      if (!isSignedIn) return;
      final pending = _pendingDeletes..addAll(removed.map((h) => h.uid));
      await _storage.setStringList(_kPendingDeletes, pending.toList());
      await _syncQuietly();
    };
    prefs.addListener(_onProfileChanged);
  }

  static const _kToken = 'account_token';
  static const _kUser = 'account_user';
  static const _kLastSync = 'account_last_sync';
  static const _kPendingDeletes = 'account_pending_deletes';
  static const _timeout = Duration(seconds: 20);

  final SharedPreferences _storage;
  final HistoryRepository _history;
  final AppPrefs _prefs;
  final http.Client _client;
  final String _baseUrl;
  final GoogleIdTokenSource _google;

  String? _token;
  AccountUser? _user;
  DateTime? _lastSyncAt;
  bool _syncing = false;
  String? _syncError;
  Future<void>? _running;
  bool _again = false;

  bool get isSignedIn => _token != null && _user != null;
  AccountUser? get user => _user;
  DateTime? get lastSyncAt => _lastSyncAt;
  bool get isSyncing => _syncing;

  /// Lỗi của lần đồng bộ gần nhất, null nếu thành công.
  String? get syncError => _syncError;

  Set<String> get _pendingDeletes =>
      (_storage.getStringList(_kPendingDeletes) ?? const []).toSet();

  // ------------------------------------------------------------ tài khoản

  Future<void> register({
    required String email,
    required String password,
    String name = '',
  }) async {
    final body = await _call(
      'POST',
      '/auth/register',
      body: {'email': email, 'password': password, 'name': name},
      authed: false,
    );
    await _signedIn(body);
  }

  Future<void> login({required String email, required String password}) async {
    final body = await _call(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
      authed: false,
    );
    await _signedIn(body);
  }

  /// Bản build này có bật đăng nhập Google không.
  bool get canUseGoogle => _google.isAvailable;

  /// Đăng nhập (hoặc tạo tài khoản) bằng Google. Trả về false khi người dùng huỷ.
  ///
  /// Email Google trùng tài khoản đã đăng ký thì máy chủ gộp vào tài khoản đó.
  Future<bool> signInWithGoogle() async {
    final String? idToken;
    try {
      idToken = await _google.signIn();
    } on GoogleAuthException catch (e) {
      throw AccountException('google_failed', e.message);
    }
    if (idToken == null) return false;
    try {
      final body = await _call(
        'POST',
        '/auth/google',
        body: {'id_token': idToken},
        authed: false,
      );
      await _signedIn(body);
    } on AccountException {
      // Lần sau cho chọn lại tài khoản Google khác.
      await _google.signOut();
      rethrow;
    }
    return true;
  }

  /// Đăng xuất. Lịch sử trên máy vẫn giữ nguyên.
  Future<void> logout() async {
    if (_token != null) {
      try {
        await _call('POST', '/auth/logout');
      } on AccountException {
        // Không gọi được máy chủ thì vẫn đăng xuất trên máy.
      }
    }
    await _google.signOut();
    await _clearSession();
  }

  /// Đổi mật khẩu. Tài khoản chưa có mật khẩu (đăng nhập Google) thì bỏ
  /// [current] để đặt mật khẩu lần đầu, sau đó đăng nhập bằng email được.
  Future<void> changePassword({String? current, required String next}) async {
    await _call(
      'POST',
      '/me/password',
      body: {'current_password': ?current, 'new_password': next},
    );
    final user = _user;
    if (user != null && !user.hasPassword) {
      await _setUser(
        AccountUser(
          id: user.id,
          email: user.email,
          name: user.name,
          skinType: user.skinType,
          birthYear: user.birthYear,
        ),
      );
      notifyListeners();
    }
  }

  /// Xoá tài khoản cùng toàn bộ lịch sử trên máy chủ. Lịch sử trên máy giữ nguyên.
  /// Tài khoản chưa có mật khẩu thì không cần [password].
  Future<void> deleteAccount({String? password}) async {
    await _call(
      'DELETE',
      '/me',
      body: password == null ? {'confirm': 'DELETE'} : {'password': password},
    );
    await _google.signOut();
    await _clearSession();
  }

  Future<void> _signedIn(Map<String, dynamic> body) async {
    final token = body['token'];
    final user = AccountUser.tryParse(body['user']);
    if (token is! String || user == null) {
      throw AccountException(
        'invalid_response',
        AppLang.t(
          'Máy chủ trả về dữ liệu không hợp lệ. Vui lòng thử lại.',
          'The server sent invalid data. Please try again.',
        ),
      );
    }
    _token = token;
    await _storage.setString(_kToken, token);
    await _storage.remove(_kPendingDeletes);
    await _setUser(user);
    await _mergeProfile(user);
    notifyListeners();
    await _syncQuietly();
  }

  Future<void> _setUser(AccountUser user) async {
    _user = user;
    await _storage.setString(_kUser, jsonEncode(user.toJson()));
  }

  Future<void> _clearSession() async {
    _token = null;
    _user = null;
    _lastSyncAt = null;
    _syncError = null;
    await _storage.remove(_kToken);
    await _storage.remove(_kUser);
    await _storage.remove(_kLastSync);
    await _storage.remove(_kPendingDeletes);
    notifyListeners();
  }

  // ------------------------------------------------------------ hồ sơ

  /// Lần đầu đăng nhập: hồ sơ trên tài khoản được ưu tiên; tài khoản chưa có
  /// hồ sơ thì lấy hồ sơ đang có trên máy.
  Future<void> _mergeProfile(AccountUser user) async {
    final remoteEmpty =
        user.name.isEmpty && user.skinType == null && user.birthYear == null;
    if (remoteEmpty) {
      await _pushProfile();
    } else {
      await _prefs.saveProfile(
        name: user.name,
        skinType: user.skinType,
        birthYear: user.birthYear,
      );
    }
  }

  void _onProfileChanged() {
    final u = _user;
    if (!isSignedIn || u == null) return;
    if (u.name == _prefs.name &&
        u.skinType == _prefs.skinType &&
        u.birthYear == _prefs.birthYear) {
      return;
    }
    unawaited(_pushProfile().catchError((_) {}));
  }

  Future<void> _pushProfile() async {
    final body = await _call(
      'PATCH',
      '/me',
      body: {
        'name': _prefs.name,
        'skin_type': _prefs.skinType,
        'birth_year': _prefs.birthYear,
      },
    );
    final user = AccountUser.tryParse(body['user']);
    if (user != null) await _setUser(user);
  }

  // ------------------------------------------------------------ đồng bộ

  /// Đồng bộ lịch sử với tài khoản. Ném [AccountException] nếu thất bại.
  /// Gọi khi đang đồng bộ thì chạy thêm một lượt sau lượt hiện tại.
  Future<void> sync() async {
    if (!isSignedIn) return;
    if (_running != null) {
      _again = true;
      return _running;
    }
    final completer = Completer<void>();
    _running = completer.future;
    // Lỗi được báo qua giá trị trả về của sync(), không qua _running.
    completer.future.catchError((_) {});
    _syncing = true;
    notifyListeners();
    try {
      do {
        _again = false;
        await _syncOnce();
      } while (_again && isSignedIn);
      _syncError = null;
      completer.complete();
    } on AccountException catch (e) {
      _syncError = e.message;
      completer.completeError(e);
      rethrow;
    } finally {
      _syncing = false;
      _running = null;
      notifyListeners();
    }
  }

  Future<void> _syncQuietly() async {
    try {
      await sync();
    } on AccountException {
      // Đã lưu vào syncError; thử lại ở lần sau.
    }
  }

  Future<void> _syncOnce() async {
    final pending = _pendingDeletes;
    final items = _history.items
        .where((h) => !pending.contains(h.uid))
        .take(1000)
        .map((h) => h.toSyncJson())
        .toList();
    final body = await _call(
      'POST',
      '/history/sync',
      body: {'items': items, 'deleted': pending.take(1000).toList()},
    );
    final remaining = _pendingDeletes.difference(pending.take(1000).toSet());
    await _storage.setStringList(_kPendingDeletes, remaining.toList());

    final remote = body['items'] is List ? body['items'] as List : const [];
    final deleted = body['deleted'] is List
        ? body['deleted'] as List
        : const [];
    await _history.applyRemote(
      items: remote
          .map(AnalysisHistory.tryParseSync)
          .whereType<AnalysisHistory>()
          .toList(),
      deletedUids: deleted.whereType<String>().toSet(),
    );
    _lastSyncAt = DateTime.now();
    await _storage.setInt(_kLastSync, _lastSyncAt!.millisecondsSinceEpoch);
  }

  // ------------------------------------------------------------ HTTP

  Future<Map<String, dynamic>> _call(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authed = true,
  }) async {
    if (_baseUrl.isEmpty) {
      throw AccountException(
        'not_configured',
        AppLang.t(
          'Dịch vụ tài khoản chưa được cấu hình. Vui lòng liên hệ bộ phận hỗ trợ.',
          'Account service is not set up. Please contact support.',
        ),
      );
    }
    final request = http.Request(method, Uri.parse('$_baseUrl$path'))
      ..headers['Content-Type'] = 'application/json';
    if (authed && _token != null) {
      request.headers['Authorization'] = 'Bearer $_token';
    }
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(_timeout),
      );
    } on TimeoutException {
      throw AccountException(
        'timeout',
        AppLang.t(
          'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
          'The server took too long to respond. Please try again.',
        ),
      );
    } catch (_) {
      throw AccountException(
        'network',
        AppLang.t(
          'Không kết nối được máy chủ. Hãy kiểm tra kết nối mạng rồi thử lại.',
          'Can\'t reach the server. Check your connection and try again.',
        ),
      );
    }

    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      decoded = null;
    }
    final map = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) return map;

    final code = map['code'] is String ? map['code'] as String : 'server';
    if (authed && response.statusCode == 401) {
      await _clearSession();
      throw AccountException(
        'unauthorized',
        AppLang.t(
          'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.',
          'Your session has expired. Please sign in again.',
        ),
      );
    }
    // Máy chủ trả câu báo lỗi tiếng Việt kèm mã: khi app hiện tiếng Anh thì
    // dịch theo mã.
    final english = AppLang.isEn
        ? _englishServerError(code, response.statusCode)
        : null;
    final message =
        english ??
        (map['error'] is String
            ? map['error'] as String
            : AppLang.t(
                'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.',
                'The server is having problems. Please try again later.',
              ));
    throw AccountException(code, message);
  }

  static String _englishServerError(String code, int status) {
    switch (code) {
      case 'invalid_email':
        return 'Invalid email address.';
      case 'weak_password':
        return 'Password must be 8 to 128 characters.';
      case 'email_taken':
        return 'This email is already registered. Please sign in.';
      case 'rate_limited':
        return 'Too many failed attempts. Please try again in 15 minutes.';
      case 'invalid_credentials':
        return status == 403
            ? 'Incorrect password.'
            : 'Incorrect email or password.';
      case 'unauthorized':
        return 'Your session has expired. Please sign in again.';
      case 'google_disabled':
        return 'Google sign-in is not enabled yet.';
      case 'invalid_google_token':
        return 'Couldn\'t verify your Google account. Please try again.';
      case 'google_unavailable':
        return 'Couldn\'t reach Google. Please try again later.';
      case 'confirm_required':
        return 'Please confirm account deletion.';
      case 'too_many_items':
        return 'Too many items in one sync.';
      case 'bad_request':
        return 'The submitted data is invalid.';
      default:
        return 'The server is having problems. Please try again later.';
    }
  }

  @override
  void dispose() {
    _prefs.removeListener(_onProfileChanged);
    _history.onAdded = null;
    _history.onRemoved = null;
    super.dispose();
  }
}
