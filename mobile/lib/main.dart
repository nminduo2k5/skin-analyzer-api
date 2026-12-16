import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_config.dart';
import 'app_scope.dart';
import 'screens/consent_screen.dart';
import 'services/account_service.dart';
import 'services/app_prefs.dart';
import 'services/history_repository.dart';
import 'services/history_store.dart';
import 'services/image_store.dart';
import 'services/skin_api_client.dart';
import 'theme/app_theme.dart';
import 'widgets/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting('vi');

  final prefs = await AppPrefs.load();
  await ImageStore.init();

  final history = HistoryRepository(
    kIsWeb ? MemoryHistoryStore() : SqliteHistoryStore(),
  );
  final account = AccountService(
    storage: await SharedPreferences.getInstance(),
    history: history,
    prefs: prefs,
  );
  // Không chờ: màn hình tự cập nhật khi dữ liệu tải xong. Đã đăng nhập thì
  // đồng bộ với tài khoản sau khi đọc xong lịch sử trên máy.
  history.load().then((_) => account.sync()).catchError((_) {});

  runApp(
    SkinAIApp(
      prefs: prefs,
      history: history,
      api: SkinApiClient(),
      account: account,
    ),
  );
}

class SkinAIApp extends StatelessWidget {
  const SkinAIApp({
    super.key,
    required this.prefs,
    required this.history,
    required this.api,
    required this.account,
  });

  final AppPrefs prefs;
  final HistoryRepository history;
  final SkinApiClient api;
  final AccountService account;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      prefs: prefs,
      history: history,
      api: api,
      account: account,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConfig.appName,
        theme: AppTheme.theme,
        home: ListenableBuilder(
          listenable: prefs,
          builder: (context, _) =>
              prefs.consentAccepted ? const MainShell() : const ConsentScreen(),
        ),
      ),
    );
  }
}
