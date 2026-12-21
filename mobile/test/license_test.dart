import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skin_app/main.dart';
import 'package:skin_app/services/account_service.dart';
import 'package:skin_app/services/app_prefs.dart';
import 'package:skin_app/services/history_repository.dart';
import 'package:skin_app/services/history_store.dart';
import 'package:skin_app/services/license_service.dart';
import 'package:skin_app/services/skin_api_client.dart';

const _spkiPrefix = [
  0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, //
  0x70, 0x03, 0x21, 0x00,
];

/// License server giả theo hợp đồng ở license_api/license-api-guide.vi.md
/// (mục 5, 6). Ký payload bằng khoá sinh lúc chạy test.
class FakeLicenseServer {
  FakeLicenseServer(this.keyPair, this.publicKeySpki, this.publicKeyRaw);

  final SimpleKeyPair keyPair;

  /// Dạng DER SPKI (60 ký tự) như tài liệu ghi.
  final String publicKeySpki;

  /// Dạng 32 byte thô (44 ký tự) như CMS/license server thật hiển thị.
  final String publicKeyRaw;
  DateTime now = DateTime.utc(2026, 12, 21, 3);
  final Set<String> trialUsed = {};
  final List<http.Request> requests = [];

  /// Tuỳ chỉnh để thử các tình huống xấu.
  SimpleKeyPair? signWith;
  String? overrideNonce;
  String? overrideHwid;
  Duration validFor = const Duration(days: 7);
  bool revoked = false;

  static Future<FakeLicenseServer> create() async {
    final kp = await Ed25519().newKeyPair();
    final pub = await kp.extractPublicKey();
    return FakeLicenseServer(
      kp,
      base64Encode([..._spkiPrefix, ...pub.bytes]),
      base64Encode(pub.bytes),
    );
  }

  Future<http.Response> _entitlement(Map body, String key, String plan) async {
    final payload = jsonEncode({
      'productId': body['productId'],
      'key': key,
      'customerId': null,
      'hwid': overrideHwid ?? body['hwid'],
      'nonce': overrideNonce ?? body['nonce'],
      'planType': plan,
      'planLabel': plan == 'trial' ? 'Dùng thử 7 ngày' : 'Gói Pro 30 ngày',
      'maxDevices': 1,
      'expiresAt': now.add(validFor).toIso8601String(),
      'issuedAt': now.toIso8601String(),
      'graceHours': 72,
    });
    final sig = await Ed25519().sign(
      utf8.encode(payload),
      keyPair: signWith ?? keyPair,
    );
    return _json({
      'success': true,
      'valid': true,
      'payloadJson': payload,
      'signature': base64Encode(sig.bytes),
      'sessionToken': 'session-$key',
      'trial': plan == 'trial',
    });
  }

  static http.Response _json(Object data, [int status = 200]) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  late final client = MockClient((request) async {
    requests.add(request);
    final body = jsonDecode(request.body) as Map;
    switch (request.url.path) {
      case '/api/v1/client/activate-trial':
        if (!trialUsed.add(body['hwid'] as String)) {
          return _json({
            'success': false,
            'code': 'TRIAL_ALREADY_USED',
            'message': 'Thiết bị đã dùng thử',
          }, 403);
        }
        return _entitlement(body, 'CLEV-TRIAL-0001', 'trial');
      case '/api/v1/client/activate-key':
        if (body['key'] != 'CLEV-GOOD-KEY1') {
          return _json({'success': false, 'message': 'Key không hợp lệ'}, 404);
        }
        return _entitlement(body, 'CLEV-GOOD-KEY1', '1_month');
      case '/api/v1/client/heartbeat':
        final auth = request.headers['Authorization'] ?? '';
        if (!auth.startsWith('Bearer session-')) {
          return _json({'success': false, 'message': 'Phiên hết hạn'}, 401);
        }
        if (revoked) {
          return _json({
            'success': false,
            'message': 'License đã bị thu hồi',
          }, 403);
        }
        return _entitlement(body, auth.substring(15), '1_month');
    }
    return _json({'success': false}, 404);
  });
}

void main() {
  late FakeLicenseServer server;
  late DateTime deviceNow;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = await FakeLicenseServer.create();
    deviceNow = server.now;
  });

  Future<LicenseService> makeService({String? publicKey}) async =>
      LicenseService(
        storage: await SharedPreferences.getInstance(),
        client: server.client,
        baseUrl: 'https://license.test',
        productId: 'clever-skincare',
        publicKey: publicKey ?? server.publicKeySpki,
        clock: () => deviceNow,
      );

  test('không có public key: tắt license, không chặn phân tích', () async {
    final license = await makeService(publicKey: '');
    await license.load();
    expect(license.enabled, isFalse);
    expect(license.status, LicenseStatus.disabled);
    expect(license.canAnalyze, isTrue);
    expect(license.requestHeaders, isEmpty);
    expect(server.requests, isEmpty);
  });

  test('nhận public key 32 byte thô như CMS hiển thị', () async {
    final license = await makeService(publicKey: server.publicKeyRaw);
    await license.load();
    expect(license.enabled, isTrue);
    await license.startTrial();
    expect(license.status, LicenseStatus.active);
  });

  test('public key sai định dạng: tắt license, không chặn', () async {
    final license = await makeService(publicKey: base64Encode([1, 2, 3]));
    expect(license.enabled, isFalse);
    expect(license.canAnalyze, isTrue);
  });

  test(
    'dùng thử: cấp giấy phép, gửi đúng metadata, chỉ một lần mỗi máy',
    () async {
      final license = await makeService();
      await license.load();
      expect(license.status, LicenseStatus.none);
      expect(license.canAnalyze, isFalse);

      await license.startTrial();
      expect(license.status, LicenseStatus.active);
      expect(license.entitlement!.isTrial, isTrue);
      expect(license.entitlement!.planLabel, 'Dùng thử 7 ngày');

      final sent = jsonDecode(server.requests.single.body) as Map;
      expect(sent['productId'], 'clever-skincare');
      expect(sent['hwid'], license.hwid);
      expect(sent['nonce'], isA<String>());
      expect(sent['appVersion'], isNotEmpty);

      // Header gửi máy chủ phân tích: base64 của đúng byte payloadJson.
      final headers = license.requestHeaders;
      expect(
        utf8.decode(base64Decode(headers['X-License-Payload']!)),
        license.entitlement!.payloadJson,
      );
      expect(headers['X-License-Signature'], license.entitlement!.signature);

      // Mở lại app: đọc từ bộ nhớ, kiểm lại chữ ký.
      final reopened = await makeService();
      await reopened.load();
      expect(reopened.status, LicenseStatus.active);
      expect(reopened.hwid, license.hwid);

      await expectLater(
        reopened.startTrial(),
        throwsA(
          isA<LicenseException>().having(
            (e) => e.code,
            'code',
            'TRIAL_ALREADY_USED',
          ),
        ),
      );
    },
  );

  test('kích hoạt key: sai key báo lỗi, đúng key thì dùng được', () async {
    final license = await makeService();
    await license.load();

    await expectLater(
      license.activateKey('clev-sai-key'),
      throwsA(isA<LicenseException>()),
    );
    expect(license.status, LicenseStatus.none);
    // Key được chuẩn hoá chữ hoa, bỏ khoảng trắng.
    expect(jsonDecode(server.requests.last.body)['key'], 'CLEV-SAI-KEY');

    await license.activateKey('  clev-good-key1 ');
    expect(license.status, LicenseStatus.active);
    expect(license.entitlement!.isTrial, isFalse);
    expect(license.entitlement!.maskedKey, 'CLEV-••••-KEY1');
  });

  test(
    'từ chối giấy phép ký bằng khoá khác, sai thiết bị hoặc sai nonce',
    () async {
      final license = await makeService();
      await license.load();

      server.signWith = await Ed25519().newKeyPair();
      await expectLater(license.startTrial(), throwsA(isA<LicenseException>()));
      server.signWith = null;

      server.overrideHwid = 'may-khac';
      await expectLater(
        license.activateKey('CLEV-GOOD-KEY1'),
        throwsA(isA<LicenseException>()),
      );
      server.overrideHwid = null;

      server.overrideNonce = 'nonce-cu';
      await expectLater(
        license.activateKey('CLEV-GOOD-KEY1'),
        throwsA(isA<LicenseException>()),
      );
      expect(license.entitlement, isNull);
      expect(license.status, LicenseStatus.none);
    },
  );

  test('giấy phép đã lưu bị sửa thì bị bỏ khi mở lại app', () async {
    final license = await makeService();
    await license.load();
    await license.activateKey('CLEV-GOOD-KEY1');

    final prefs = await SharedPreferences.getInstance();
    final payload = prefs.getString('license_payload_json')!;
    await prefs.setString(
      'license_payload_json',
      payload.replaceFirst('1_month', 'lifetime'),
    );
    // Không có phiên: không heartbeat nền khôi phục giấy phép trong lúc kiểm.
    await prefs.remove('license_session_token');

    final reopened = await makeService();
    await reopened.load();
    expect(reopened.entitlement, isNull);
    expect(reopened.status, LicenseStatus.none);
  });

  test('quá ân hạn offline hoặc chỉnh lùi đồng hồ: cần làm mới', () async {
    final license = await makeService();
    await license.load();
    await license.activateKey('CLEV-GOOD-KEY1');

    deviceNow = server.now.add(const Duration(hours: 73));
    expect(license.status, LicenseStatus.needsRefresh);
    expect(license.canAnalyze, isFalse);

    server.now = deviceNow;
    await license.refresh();
    expect(license.status, LicenseStatus.active);

    // Lùi đồng hồ máy 1 ngày so với lần dùng gần nhất.
    deviceNow = deviceNow.subtract(const Duration(days: 1));
    expect(license.status, LicenseStatus.needsRefresh);
  });

  test('hết hạn và bị thu hồi', () async {
    final license = await makeService();
    await license.load();
    server.validFor = const Duration(hours: 1);
    await license.activateKey('CLEV-GOOD-KEY1');

    deviceNow = server.now.add(const Duration(hours: 2));
    expect(license.status, LicenseStatus.expired);

    server.revoked = true;
    await expectLater(license.refresh(), throwsA(isA<LicenseException>()));
    expect(license.entitlement, isNull);
    expect(license.status, LicenseStatus.expired);
  });

  test('máy chủ phân tích nhận header license và báo lỗi license', () async {
    late http.Request sent;
    final api = SkinApiClient(
      baseUrl: 'https://api.test',
      licenseHeaders: () => {
        'X-License-Payload': 'cGF5bG9hZA==',
        'X-License-Signature': 'c2ln',
      },
      client: MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'success': false,
            'code': 'license_expired',
            'error': 'Giấy phép đã hết hạn',
          }),
          403,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    await expectLater(
      api.analyze(Uint8List.fromList([1, 2, 3])),
      throwsA(
        isA<ApiException>()
            .having((e) => e.kind, 'kind', ApiErrorKind.license)
            .having((e) => e.detail, 'detail', 'license_expired'),
      ),
    );
    expect(sent.headers['X-License-Payload'], 'cGF5bG9hZA==');
    expect(sent.headers['X-License-Signature'], 'c2ln');
  });

  testWidgets('tab Tài khoản: mở Bản quyền, bấm dùng thử', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'app_locale': 'vi',
      'consent_accepted_v1': true,
    });
    final prefs = await AppPrefs.load();
    final storage = await SharedPreferences.getInstance();
    final repo = HistoryRepository(MemoryHistoryStore());
    await repo.load();
    final down = MockClient((_) async => http.Response('', 500));
    final license = LicenseService(
      storage: storage,
      client: server.client,
      baseUrl: 'https://license.test',
      productId: 'clever-skincare',
      publicKey: server.publicKeySpki,
      clock: () => deviceNow,
    );
    await tester.runAsync(license.load);

    await tester.pumpWidget(
      SkinAIApp(
        prefs: prefs,
        history: repo,
        api: SkinApiClient(client: down, baseUrl: 'https://api.test'),
        account: AccountService(
          storage: storage,
          history: repo,
          prefs: prefs,
          client: down,
          baseUrl: 'https://api.test',
        ),
        license: license,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tài khoản').last);
    await tester.pumpAndSettle();
    expect(find.text('Chưa kích hoạt'), findsOneWidget);

    await tester.tap(find.text('Bản quyền'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dùng thử miễn phí'));
    // Ký/kiểm chữ ký chạy bất đồng bộ thật.
    await tester.runAsync(
      () => Future.doWhile(() async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return license.busy || license.entitlement == null;
      }),
    );
    await tester.pumpAndSettle();

    expect(license.status, LicenseStatus.active);
    // Thành công thì màn Bản quyền tự đóng, tab Tài khoản hiện trạng thái mới.
    expect(find.textContaining('Đang dùng thử'), findsOneWidget);

    await tester.tap(find.text('Bản quyền'));
    await tester.pumpAndSettle();
    expect(find.text('Gói: Dùng thử 7 ngày'), findsOneWidget);
    expect(find.text('Nhập key khác'), findsOneWidget);
  });
}
