import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skin_app/main.dart';
import 'package:skin_app/models/analysis_history.dart';
import 'package:skin_app/services/account_service.dart';
import 'package:skin_app/services/app_prefs.dart';
import 'package:skin_app/services/history_repository.dart';
import 'package:skin_app/services/history_store.dart';
import 'package:skin_app/services/license_service.dart';
import 'package:skin_app/services/skin_api_client.dart';

Future<(AppPrefs, HistoryRepository)> pumpApp(
  WidgetTester tester, {
  Map<String, Object> stored = const {},
  List<AnalysisHistory> history = const [],
}) async {
  // Màn hình điện thoại thông dụng (360x800 dp).
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  // Môi trường test mặc định là tiếng Anh: ghim tiếng Việt, trừ khi test tự chọn.
  SharedPreferences.setMockInitialValues({'app_locale': 'vi', ...stored});
  final prefs = await AppPrefs.load();
  final repo = HistoryRepository(MemoryHistoryStore());
  for (final h in history) {
    await repo.add(h);
  }
  await repo.load();
  final account = AccountService(
    storage: await SharedPreferences.getInstance(),
    history: repo,
    prefs: prefs,
    client: MockClient((_) async => http.Response('', 500)),
    baseUrl: 'https://api.test',
  );

  await tester.pumpWidget(
    SkinAIApp(
      prefs: prefs,
      history: repo,
      api: SkinApiClient(
        client: MockClient((_) async => http.Response('', 500)),
        baseUrl: 'https://api.test',
      ),
      account: account,
      // Không cấu hình public key: license tắt như bản build hiện tại.
      license: LicenseService(
        storage: await SharedPreferences.getInstance(),
        client: MockClient((_) async => http.Response('', 500)),
        publicKey: '',
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (prefs, repo);
}

const consented = {'consent_accepted_v1': true};

AnalysisHistory entry(int score, DateTime at, List<Detection> detections) {
  return AnalysisHistory(
    imagePath: '',
    annotatedPath: '',
    score: score,
    totalIssues: detections.fold(0, (a, d) => a + d.count),
    detections: detections,
    createdAt: at,
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('vi'));

  testWidgets('lần đầu mở phải đồng ý mới vào được ứng dụng', (tester) async {
    final (prefs, _) = await pumpApp(tester);

    expect(find.textContaining('Chào mừng'), findsOneWidget);
    expect(find.text('Trang chủ'), findsNothing);

    final start = find.widgetWithText(FilledButton, 'Bắt đầu');
    expect(tester.widget<FilledButton>(start).onPressed, isNull);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(start);
    await tester.pumpAndSettle();

    expect(prefs.consentAccepted, isTrue);
    expect(find.text('Chào bạn'), findsOneWidget);
    expect(find.text('Trang chủ'), findsOneWidget);
  });

  testWidgets('chưa có dữ liệu thì hiện trạng thái trống, không có số giả', (
    tester,
  ) async {
    await pumpApp(tester, stored: consented);

    expect(find.text('Chào bạn'), findsOneWidget);
    expect(find.textContaining('Chưa có lần phân tích nào'), findsOneWidget);
    expect(find.textContaining('Messi'), findsNothing);

    await tester.tap(find.text('Lịch sử').last);
    await tester.pumpAndSettle();
    expect(find.text('Chưa có lịch sử phân tích'), findsOneWidget);

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Hồ sơ của bạn'), findsOneWidget);
    expect(find.textContaining('Messi'), findsNothing);
  });

  testWidgets('lịch sử, so sánh, kết quả và gợi ý sản phẩm theo dữ liệu thật', (
    tester,
  ) async {
    final now = DateTime.now();
    await pumpApp(
      tester,
      stored: {...consented, 'profile_name': 'Minh Anh'},
      history: [
        entry(70, now.subtract(const Duration(days: 7)), const [
          Detection(classId: 5, name: 'Mụn trứng cá', count: 12),
          Detection(classId: 7, name: 'Tàn nhang', count: 3),
        ]),
        entry(84, now, const [
          Detection(classId: 5, name: 'Mụn trứng cá', count: 8),
        ]),
      ],
    );

    // Trang chủ: tên thật, chênh lệch điểm thật.
    expect(find.text('Chào Minh Anh'), findsOneWidget);
    expect(find.text('Tăng 14 điểm so với lần trước'), findsOneWidget);
    expect(find.text('1 vùng cần chăm sóc'), findsNothing);
    expect(find.text('8 vùng cần chăm sóc'), findsOneWidget);

    // Lịch sử: vấn đề đã hết (tàn nhang) vẫn hiện với mức giảm.
    await tester.ensureVisible(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    expect(find.text('So sánh với lần trước'), findsOneWidget);
    expect(find.text('Xu hướng điểm da'), findsOneWidget);
    expect(find.text('-4'), findsOneWidget);
    expect(find.text('-3'), findsOneWidget);
    expect(find.text('2 lần'), findsOneWidget);

    // Mở kết quả từ lịch sử và xem gợi ý theo đúng loại vấn đề.
    await tester.ensureVisible(find.textContaining('8 vùng •'));
    await tester.tap(find.textContaining('8 vùng •'));
    await tester.pumpAndSettle();
    expect(find.text('Kết quả phân tích'), findsOneWidget);
    expect(find.text('8 vùng được phát hiện'), findsOneWidget);
    expect(find.textContaining('không thay thế chẩn đoán'), findsOneWidget);
    await tester.ensureVisible(find.text('Mụn trứng cá'));
    await tester.tap(find.text('Mụn trứng cá'));
    await tester.pumpAndSettle();
    // Lời khuyên: thói quen sống → chăm sóc → khi nào đi khám → sản phẩm tham khảo.
    expect(find.text('Thói quen nên có'), findsOneWidget);
    expect(find.text('Chăm sóc da mỗi ngày'), findsOneWidget);
    expect(find.textContaining('không nặn mụn'), findsOneWidget);
    expect(find.textContaining('Khi nào nên đi khám'), findsOneWidget);
    await tester.ensureVisible(find.text('Sản phẩm tham khảo'));
    expect(find.text('Sản phẩm tham khảo'), findsOneWidget);
    // 2 sản phẩm ưu tiên cho mụn trứng cá, có tên hãng, không còn nhãn "Đối tác".
    expect(find.text('Effaclar Duo+M'), findsOneWidget);
    expect(find.text('Blemish Control Cleanser'), findsOneWidget);
    expect(find.text('Đối tác'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Sản phẩm: mục khớp với mụn trứng cá được đưa lên nhóm phù hợp.
    await tester.tap(find.text('Sản phẩm'));
    await tester.pumpAndSettle();
    expect(find.text('Phù hợp với kết quả của bạn'), findsOneWidget);
    expect(find.text('Mụn trứng cá'), findsWidgets);

    // Lọc theo vấn đề da: chỉ còn sản phẩm cho lão hóa.
    final agingChip = find.widgetWithText(ChoiceChip, 'Lão hóa');
    await tester.ensureVisible(agingChip);
    await tester.pumpAndSettle();
    await tester.tap(agingChip);
    await tester.pumpAndSettle();
    expect(find.text('Cho lão hóa'), findsOneWidget);
    expect(find.text('Retinol 1% in Squalane'), findsOneWidget);
    expect(find.text('Effaclar Duo+M'), findsNothing);
  });

  testWidgets('xoá một kết quả cập nhật ngay mọi màn hình', (tester) async {
    final (_, repo) = await pumpApp(
      tester,
      stored: consented,
      history: [
        entry(90, DateTime.now(), const [
          Detection(classId: 6, name: 'Nám', count: 5),
        ]),
      ],
    );

    await tester.ensureVisible(find.text('Phân tích da'));
    await tester.tap(find.text('Phân tích da'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Xoá kết quả này'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá'));
    await tester.pumpAndSettle();

    expect(repo.total, 0);
    expect(find.textContaining('Chưa có lần phân tích nào'), findsOneWidget);
  });

  testWidgets('nút lưu ảnh báo lỗi rõ ràng khi ảnh không còn', (tester) async {
    await pumpApp(
      tester,
      stored: consented,
      history: [
        AnalysisHistory(
          imagePath: 'anh_da_bi_xoa.jpg',
          annotatedPath: '',
          score: 90,
          totalIssues: 5,
          detections: const [Detection(classId: 6, name: 'Nám', count: 5)],
          createdAt: DateTime.now(),
        ),
      ],
    );

    await tester.ensureVisible(find.text('Phân tích da'));
    await tester.tap(find.text('Phân tích da'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Lưu ảnh về máy'), findsOneWidget);
    await tester.tap(find.text('Lưu ảnh gốc'));
    await tester.pump();
    expect(find.text('Ảnh không còn trên thiết bị.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('lưu hồ sơ và rút lại đồng ý', (tester) async {
    final (prefs, repo) = await pumpApp(
      tester,
      stored: consented,
      history: [entry(90, DateTime.now(), const [])],
    );

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thông tin cá nhân'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lan');
    await tester.tap(find.text('Da dầu'));
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(prefs.name, 'Lan');
    expect(prefs.skinType, 'Da dầu');
    expect(find.text('Lan'), findsOneWidget);
    expect(find.text('Da dầu'), findsOneWidget);

    // Chờ thông báo "Đã lưu hồ sơ" tự tắt để nó không che các nút.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quyền riêng tư & dữ liệu'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Xoá mọi dữ liệu và rút lại đồng ý'),
      200,
    );
    await tester.tap(find.text('Xoá mọi dữ liệu và rút lại đồng ý'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá tất cả'));
    await tester.pumpAndSettle();

    expect(repo.total, 0);
    expect(prefs.consentAccepted, isFalse);
    expect(prefs.name, '');
    expect(find.textContaining('Chào mừng'), findsOneWidget);
  });

  testWidgets('tab Tài khoản mời đăng nhập để sao lưu, không bắt buộc', (
    tester,
  ) async {
    await pumpApp(tester, stored: consented);
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();

    expect(find.text('Sao lưu lịch sử'), findsOneWidget);
    await tester.tap(find.text('Sao lưu lịch sử'));
    await tester.pumpAndSettle();

    expect(find.text('Đăng nhập'), findsWidgets);
    expect(
      find.textContaining('Ảnh khuôn mặt không được tải lên'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Nhập email hợp lệ, ví dụ ten@gmail.com'), findsOneWidget);

    await tester.tap(find.text('Chưa có tài khoản? Tạo tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Tên (không bắt buộc)'), findsOneWidget);
  });

  testWidgets('kết quả tải về từ tài khoản không có ảnh thì ẩn nút lưu ảnh', (
    tester,
  ) async {
    await pumpApp(
      tester,
      stored: consented,
      history: [
        entry(50, DateTime.now(), const [
          Detection(classId: 6, name: 'Nám', count: 1),
        ]),
      ],
    );
    await tester.ensureVisible(find.text('Phân tích da'));
    await tester.tap(find.text('Phân tích da'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Lưu ảnh về máy'), findsNothing);
    expect(find.text('Lưu ảnh gốc'), findsNothing);
    expect(find.textContaining('Ảnh chỉ lưu trên máy đã chụp'), findsOneWidget);
  });

  testWidgets('máy để tiếng Anh thì app hiện tiếng Anh', (tester) async {
    await pumpApp(tester, stored: {...consented, 'app_locale': 'en'});
    expect(find.text('Home'), findsWidgets);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Products'), findsWidgets);
    expect(find.text('Account'), findsWidgets);
    expect(find.text('Trang chủ'), findsNothing);
  });

  testWidgets('đổi ngôn ngữ ngay trong tab Tài khoản', (tester) async {
    final (prefs, _) = await pumpApp(tester, stored: consented);
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ngôn ngữ'));
    await tester.tap(find.text('Ngôn ngữ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(prefs.localeCode, 'en');
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Products'), findsWidgets);
    expect(find.text('Tài khoản'), findsNothing);
  });
}
