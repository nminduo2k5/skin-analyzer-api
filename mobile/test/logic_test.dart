import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skin_app/models/analysis_history.dart';
import 'package:skin_app/models/skin_condition.dart';
import 'package:skin_app/services/history_repository.dart';
import 'package:skin_app/services/history_store.dart';
import 'package:skin_app/services/skin_api_client.dart';

AnalysisHistory entry(int score, DateTime at, {List<Detection>? detections}) {
  return AnalysisHistory(
    imagePath: '',
    annotatedPath: '',
    score: score,
    totalIssues: (100 - score) ~/ 2,
    detections: detections ?? const [],
    createdAt: at,
  );
}

void main() {
  group('AnalysisHistory', () {
    test('giữ nguyên dữ liệu qua toMap/fromMap', () {
      final original = AnalysisHistory(
        id: 7,
        imagePath: 'a.jpg',
        annotatedPath: 'b.jpg',
        score: 84,
        totalIssues: 8,
        detections: const [
          Detection(classId: 5, name: 'Mụn trứng cá', count: 6),
          Detection(classId: 6, name: 'Nám', count: 2),
        ],
        createdAt: DateTime(2026, 12, 15, 9, 30),
      );
      final copy = AnalysisHistory.fromMap(original.toMap());
      expect(copy.id, 7);
      expect(copy.imagePath, 'a.jpg');
      expect(copy.annotatedPath, 'b.jpg');
      expect(copy.score, 84);
      expect(copy.detections.map((d) => d.count), [6, 2]);
      expect(copy.detections.first.name, 'Mụn trứng cá');
      expect(copy.createdAt, DateTime(2026, 12, 15, 9, 30));
    });

    test('không lưu ảnh base64 vào cơ sở dữ liệu', () {
      expect(entry(90, DateTime(2026)).toMap()['annotatedImage'], '');
    });

    test('bỏ qua dữ liệu hỏng thay vì ném lỗi', () {
      final h = AnalysisHistory.fromMap({
        'id': 1,
        'imagePath': 'x',
        'score': 50,
        'totalIssues': 25,
        'results': 'không phải json',
        'createdAt': 'sai định dạng',
      });
      expect(h.detections, isEmpty);
      expect(h.annotatedPath, '');
      expect(
        Detection.parseList([
          {'class_id': 1, 'count': 2, 'name': 'A'},
          {'class_id': 'x'},
          'rác',
        ]),
        hasLength(1),
      );
    });
  });

  group('SkinCondition', () {
    test('mỗi lớp của mô hình có thông tin và màu riêng', () {
      expect(SkinCondition.all, hasLength(8));
      for (var i = 0; i < 8; i++) {
        expect(SkinCondition.all[i].classId, i);
        final c = SkinCondition.all[i];
        expect(c.lifestyle, isNotEmpty);
        expect(c.care, isNotEmpty);
        expect(c.seeDoctor, isNotEmpty);
        expect(c.description, isNotEmpty);
      }
      expect(SkinCondition.all.map((c) => c.color).toSet(), hasLength(8));
      expect(SkinCondition.byId(99), isNull);
      expect(SkinCondition.nameFor(99, fallback: 'Lạ'), 'Lạ');
    });

    test('xếp loại điểm', () {
      expect(ScoreGrade.of(100).label, 'Tốt');
      expect(ScoreGrade.of(80).label, 'Tốt');
      expect(ScoreGrade.of(79).label, 'Khá');
      expect(ScoreGrade.of(40).label, 'Trung bình');
      expect(ScoreGrade.of(0).label, 'Cần chăm sóc');
    });
  });

  group('HistoryRepository', () {
    test('chưa có dữ liệu thì không bịa số liệu', () async {
      final repo = HistoryRepository(MemoryHistoryStore());
      await repo.load();
      expect(repo.isLoaded, isTrue);
      expect(repo.total, 0);
      expect(repo.averageScore, isNull);
      expect(repo.improvement, isNull);
      expect(repo.daysUsed, 0);
    });

    test('tính thống kê và thông báo cho màn hình', () async {
      final repo = HistoryRepository(MemoryHistoryStore());
      await repo.load();
      var notified = 0;
      repo.addListener(() => notified++);

      final now = DateTime.now();
      await repo.add(entry(60, now.subtract(const Duration(days: 3))));
      await repo.add(entry(71, now));

      expect(notified, 2);
      expect(repo.total, 2);
      expect(repo.latest!.score, 71);
      expect(repo.averageScore, 66); // (60 + 71) / 2 = 65.5
      expect(repo.improvement, 11);
      expect(repo.daysUsed, 4);
      expect(repo.latest!.id, isNotNull);

      await repo.remove(repo.latest!);
      expect(repo.total, 1);
      expect(repo.improvement, isNull);

      await repo.clear();
      expect(repo.items, isEmpty);
    });

    test('dữ liệu còn nguyên sau khi tải lại', () async {
      final store = MemoryHistoryStore();
      final first = HistoryRepository(store);
      await first.add(entry(88, DateTime(2026, 1, 1)));
      await first.add(entry(92, DateTime(2026, 2, 1)));

      final second = HistoryRepository(store);
      await second.load();
      expect(second.items.map((h) => h.score), [92, 88]);
    });
  });

  group('SkinApiClient', () {
    final image = Uint8List.fromList([1, 2, 3]);

    SkinApiClient clientWith(
      Future<http.Response> Function(http.Request) handler, {
      String baseUrl = 'https://api.test',
      Duration? timeout,
    }) {
      return SkinApiClient(
        client: MockClient(handler),
        baseUrl: baseUrl,
        timeout: timeout,
      );
    }

    Future<ApiErrorKind> kindOf(SkinApiClient client) async {
      try {
        await client.analyze(image);
      } on ApiException catch (e) {
        expect(e.userMessage, isNotEmpty);
        return e.kind;
      }
      fail('phải ném ApiException');
    }

    test('gửi ảnh base64 và đọc kết quả', () async {
      late http.Request sent;
      final client = clientWith((request) async {
        sent = request;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'success': true,
              'score': 84,
              'total_issues': 8,
              'results': [
                {'name': 'Mụn trứng cá', 'count': 8, 'class_id': 5},
              ],
              'annotated_image': base64Encode([9, 9]),
            }),
          ),
          200,
        );
      });

      final result = await client.analyze(image);
      expect(sent.url.toString(), 'https://api.test/analyze');
      expect(jsonDecode(sent.body)['image'], base64Encode(image));
      expect(result.score, 84);
      expect(result.totalIssues, 8);
      expect(result.detections.single.name, 'Mụn trứng cá');
      expect(result.annotatedImage, [9, 9]);
    });

    test('bản phát hành chưa cấu hình máy chủ thì không gọi mạng', () async {
      var called = false;
      final client = clientWith((_) async {
        called = true;
        return http.Response('', 200);
      }, baseUrl: '');
      expect(await kindOf(client), ApiErrorKind.notConfigured);
      expect(called, isFalse);
    });

    test('phân loại lỗi để báo cho người dùng', () async {
      expect(
        await kindOf(clientWith((_) async => http.Response('oops', 500))),
        ApiErrorKind.server,
      );
      expect(
        await kindOf(
          clientWith(
            (_) async => http.Response('{"success":false,"error":"x"}', 200),
          ),
        ),
        ApiErrorKind.server,
      );
      expect(
        await kindOf(clientWith((_) async => http.Response('<html>', 200))),
        ApiErrorKind.invalidResponse,
      );
      expect(
        await kindOf(
          clientWith((_) async => http.Response('{"success":true}', 200)),
        ),
        ApiErrorKind.invalidResponse,
      );
      expect(
        await kindOf(
          clientWith((_) async => throw http.ClientException('no route')),
        ),
        ApiErrorKind.network,
      );
      expect(
        await kindOf(
          clientWith((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 200));
            return http.Response('{}', 200);
          }, timeout: const Duration(milliseconds: 20)),
        ),
        ApiErrorKind.timeout,
      );
    });

    test('thông báo lỗi không lộ chi tiết kỹ thuật', () {
      const e = ApiException(ApiErrorKind.network, 'SocketException: 10.0.2.2');
      expect(e.userMessage, isNot(contains('Socket')));
      expect(e.userMessage, isNot(contains('10.0.2.2')));
    });
  });
}
