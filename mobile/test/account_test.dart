import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skin_app/models/analysis_history.dart';
import 'package:skin_app/l10n/l10n.dart';
import 'package:skin_app/services/account_service.dart';
import 'package:skin_app/services/app_prefs.dart';
import 'package:skin_app/services/google_auth.dart';
import 'package:skin_app/services/history_repository.dart';
import 'package:skin_app/services/history_store.dart';

/// Máy chủ tài khoản giả, giữ dữ liệu trong bộ nhớ giống accounts.py.
class FakeServer {
  final Map<String, Map<String, dynamic>> items = {};
  final Set<String> deleted = {};
  Map<String, dynamic> profile = {
    'id': 'u1',
    'email': 'an@example.com',
    'name': '',
    'skin_type': null,
    'birth_year': null,
  };
  final List<http.Request> requests = [];
  bool expired = false;

  late final client = MockClient((request) async {
    requests.add(request);
    final body = request.body.isEmpty ? {} : jsonDecode(request.body) as Map;
    http.Response json(Object data, [int status = 200]) => http.Response(
      jsonEncode(data),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

    final path = request.url.path;
    if (path == '/auth/google') {
      if (body['id_token'] != 'google-id-token') {
        return json({
          'success': false,
          'code': 'invalid_google_token',
          'error': 'Không xác minh được tài khoản Google. Vui lòng thử lại.',
        }, 401);
      }
      profile = {...profile, 'email': 'chi@gmail.com', 'has_password': false};
      return json({
        'success': true,
        'token': 'tok',
        'user': profile,
        'created': true,
      });
    }
    if (path == '/auth/login') {
      if (body['password'] != 'matkhau123') {
        return json({
          'success': false,
          'code': 'invalid_credentials',
          'error': 'Email hoặc mật khẩu không đúng.',
        }, 401);
      }
      return json({'success': true, 'token': 'tok', 'user': profile});
    }
    if (request.headers['Authorization'] != 'Bearer tok' || expired) {
      return json({'success': false, 'code': 'unauthorized'}, 401);
    }
    if (path == '/me' && request.method == 'PATCH') {
      profile = {...profile, ...body};
      return json({'success': true, 'user': profile});
    }
    if (path == '/history/sync') {
      deleted.addAll((body['deleted'] as List).cast<String>());
      for (final raw in body['items'] as List) {
        final item = raw as Map<String, dynamic>;
        if (!deleted.contains(item['id'])) items[item['id'] as String] = item;
      }
      items.removeWhere((id, _) => deleted.contains(id));
      return json({
        'success': true,
        'items': items.values.toList(),
        'deleted': deleted.toList(),
      });
    }
    if (path == '/me/password') {
      profile = {...profile, 'has_password': true};
      return json({'success': true});
    }
    if (path == '/me' && request.method == 'DELETE') {
      return json({'success': true});
    }
    if (path == '/auth/logout') return json({'success': true});
    return json({'success': false}, 404);
  });
}

AnalysisHistory entry(int score, {String? uid, String image = 'a.jpg'}) =>
    AnalysisHistory(
      uid: uid,
      imagePath: image,
      annotatedPath: '',
      score: score,
      totalIssues: 2,
      detections: const [Detection(classId: 5, name: 'Mụn trứng cá', count: 2)],
      createdAt: DateTime(2026, 12, 16, 9, score),
    );

/// Nguồn Google giả: trả token cố định, hoặc null khi "người dùng huỷ".
class FakeGoogle implements GoogleIdTokenSource {
  String? token = 'google-id-token';
  Object? error;
  int signOuts = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<String?> signIn() async {
    if (error != null) throw error!;
    return token;
  }

  @override
  Future<void> signOut() async => signOuts++;
}

Future<(AccountService, HistoryRepository, AppPrefs, FakeServer)> setup({
  Map<String, Object> stored = const {},
  GoogleIdTokenSource? google,
}) async {
  SharedPreferences.setMockInitialValues(stored);
  final storage = await SharedPreferences.getInstance();
  final prefs = await AppPrefs.load();
  final history = HistoryRepository(MemoryHistoryStore());
  await history.load();
  final server = FakeServer();
  final account = AccountService(
    storage: storage,
    history: history,
    prefs: prefs,
    client: server.client,
    baseUrl: 'https://api.test',
    google: google,
  );
  return (account, history, prefs, server);
}

void main() {
  test('dữ liệu đồng bộ không bao giờ chứa ảnh', () {
    final json = entry(40).toSyncJson();
    expect(json.keys, {'id', 'score', 'total_issues', 'created_at', 'results'});
    expect(jsonEncode(json), isNot(contains('a.jpg')));
    final back = AnalysisHistory.tryParseSync(json)!;
    expect(back.uid, json['id']);
    expect(back.hasImage, isFalse);
    expect(back.createdAt, DateTime(2026, 12, 16, 9, 40));
    expect(AnalysisHistory.tryParseSync({'id': 'x'}), isNull);
  });

  test('chưa đăng nhập thì không gọi mạng', () async {
    final (account, history, _, server) = await setup();
    await history.add(entry(40));
    await history.remove(history.items.first);
    expect(account.isSignedIn, isFalse);
    expect(server.requests, isEmpty);
  });

  test('sai mật khẩu báo lỗi của máy chủ', () async {
    final (account, _, _, _) = await setup();
    await expectLater(
      account.login(email: 'an@example.com', password: 'sai'),
      throwsA(
        isA<AccountException>().having(
          (e) => e.message,
          'message',
          'Email hoặc mật khẩu không đúng.',
        ),
      ),
    );
    expect(account.isSignedIn, isFalse);
  });

  test('app tiếng Anh: dịch lỗi máy chủ theo mã', () async {
    final (account, _, _, _) = await setup();
    AppLang.code = 'en';
    addTearDown(() => AppLang.code = 'vi');
    await expectLater(
      account.login(email: 'an@example.com', password: 'sai'),
      throwsA(
        isA<AccountException>().having(
          (e) => e.message,
          'message',
          'Incorrect email or password.',
        ),
      ),
    );
  });

  test('đăng nhập: gửi hồ sơ trên máy lên và sao lưu lịch sử', () async {
    final (account, history, prefs, server) = await setup();
    await prefs.saveProfile(name: 'An', skinType: 'Da dầu', birthYear: 1999);
    await history.add(entry(40));

    await account.login(email: 'an@example.com', password: 'matkhau123');

    expect(account.isSignedIn, isTrue);
    expect(server.profile['name'], 'An');
    expect(server.profile['birth_year'], 1999);
    expect(server.items.keys, [history.items.first.uid]);
    expect(account.lastSyncAt, isNotNull);
    for (final r in server.requests) {
      expect(r.body, isNot(contains('a.jpg')));
    }
  });

  test('tài khoản có hồ sơ thì lấy hồ sơ về máy', () async {
    final (account, _, prefs, server) = await setup();
    server.profile = {...server.profile, 'name': 'Bình', 'skin_type': 'Da khô'};
    await account.login(email: 'an@example.com', password: 'matkhau123');
    expect(prefs.name, 'Bình');
    expect(prefs.skinType, 'Da khô');
  });

  test('nhận lịch sử từ máy khác và xoá theo máy khác', () async {
    final (account, history, _, server) = await setup();
    await history.add(entry(40, uid: 'local000001'));
    server.items['remote00001'] = entry(70, uid: 'remote00001').toSyncJson();

    await account.login(email: 'an@example.com', password: 'matkhau123');
    expect(history.items.map((h) => h.uid), ['remote00001', 'local000001']);
    expect(history.items.first.hasImage, isFalse);

    // Máy khác xoá mục local000001.
    server.deleted.add('local000001');
    server.items.remove('local000001');
    await account.sync();
    expect(history.items.map((h) => h.uid), ['remote00001']);
  });

  test('xoá trên máy thì xoá cả bản sao lưu', () async {
    final (account, history, _, server) = await setup();
    await account.login(email: 'an@example.com', password: 'matkhau123');
    await history.add(entry(40, uid: 'local000001'));
    await account.sync();
    expect(server.items.keys, ['local000001']);

    await history.remove(history.items.first);
    await account.sync();
    expect(server.items, isEmpty);
    expect(server.deleted, contains('local000001'));
  });

  test('phiên hết hạn thì tự đăng xuất, lịch sử trên máy còn nguyên', () async {
    final (account, history, _, server) = await setup();
    await account.login(email: 'an@example.com', password: 'matkhau123');
    await history.add(entry(40));
    server.expired = true;
    await expectLater(account.sync(), throwsA(isA<AccountException>()));
    expect(account.isSignedIn, isFalse);
    expect(history.total, 1);
  });

  test('đăng nhập được giữ sau khi mở lại ứng dụng', () async {
    final (account, history, prefs, server) = await setup();
    await account.login(email: 'an@example.com', password: 'matkhau123');
    final again = AccountService(
      storage: await SharedPreferences.getInstance(),
      history: history,
      prefs: prefs,
      client: server.client,
      baseUrl: 'https://api.test',
    );
    expect(again.isSignedIn, isTrue);
    expect(again.user!.email, 'an@example.com');
  });

  group('đăng nhập Google', () {
    test(
      'thành công: lưu phiên, tài khoản chưa có mật khẩu, sao lưu lịch sử',
      () async {
        final google = FakeGoogle();
        final (account, history, _, server) = await setup(google: google);
        await history.add(entry(41));
        expect(await account.signInWithGoogle(), isTrue);
        expect(account.isSignedIn, isTrue);
        expect(account.user!.email, 'chi@gmail.com');
        expect(account.user!.hasPassword, isFalse);
        final sent = server.requests.firstWhere(
          (r) => r.url.path == '/auth/google',
        );
        expect(jsonDecode(sent.body), {'id_token': 'google-id-token'});
        expect(server.items, hasLength(1));
      },
    );

    test('người dùng huỷ: không gọi máy chủ, vẫn chưa đăng nhập', () async {
      final google = FakeGoogle()..token = null;
      final (account, _, _, server) = await setup(google: google);
      expect(await account.signInWithGoogle(), isFalse);
      expect(account.isSignedIn, isFalse);
      expect(server.requests, isEmpty);
    });

    test('lỗi Google hoặc máy chủ từ chối: báo lỗi tiếng Việt', () async {
      final google = FakeGoogle()
        ..error = const GoogleAuthException(
          'Đăng nhập Google chưa được cấu hình đúng.',
        );
      final (account, _, _, _) = await setup(google: google);
      await expectLater(
        account.signInWithGoogle(),
        throwsA(
          isA<AccountException>().having(
            (e) => e.message,
            'message',
            contains('cấu hình'),
          ),
        ),
      );
      google
        ..error = null
        ..token = 'token-gia';
      await expectLater(
        account.signInWithGoogle(),
        throwsA(
          isA<AccountException>().having(
            (e) => e.code,
            'code',
            'invalid_google_token',
          ),
        ),
      );
      // Bị từ chối thì quên tài khoản Google để lần sau chọn lại.
      expect(google.signOuts, 1);
      expect(account.isSignedIn, isFalse);
    });

    test('đặt mật khẩu lần đầu không gửi mật khẩu cũ', () async {
      final (account, _, _, server) = await setup(google: FakeGoogle());
      await account.signInWithGoogle();
      await account.changePassword(next: 'matkhaumoi1');
      final sent = server.requests.lastWhere(
        (r) => r.url.path == '/me/password',
      );
      expect(jsonDecode(sent.body), {'new_password': 'matkhaumoi1'});
      expect(account.user!.hasPassword, isTrue);
    });

    test(
      'xoá tài khoản chưa có mật khẩu gửi xác nhận, đăng xuất cả Google',
      () async {
        final google = FakeGoogle();
        final (account, _, _, server) = await setup(google: google);
        await account.signInWithGoogle();
        await account.deleteAccount();
        final sent = server.requests.lastWhere((r) => r.url.path == '/me');
        expect(sent.method, 'DELETE');
        expect(jsonDecode(sent.body), {'confirm': 'DELETE'});
        expect(account.isSignedIn, isFalse);
        expect(google.signOuts, 1);
      },
    );
  });
}
