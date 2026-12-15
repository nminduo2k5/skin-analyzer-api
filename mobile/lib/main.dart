import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app_config.dart';
import 'app_scope.dart';
import 'screens/consent_screen.dart';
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
  // Không chờ: màn hình tự cập nhật khi dữ liệu tải xong.
  history.load();

  runApp(SkinAIApp(prefs: prefs, history: history, api: SkinApiClient()));
}

class SkinAIApp extends StatelessWidget {
  const SkinAIApp({
    super.key,
    required this.prefs,
    required this.history,
    required this.api,
  });

  final AppPrefs prefs;
  final HistoryRepository history;
  final SkinApiClient api;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      prefs: prefs,
      history: history,
      api: api,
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
