import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_config.dart';
import 'app_scope.dart';
import 'l10n/l10n.dart';
import 'screens/consent_screen.dart';
import 'services/account_service.dart';
import 'services/app_prefs.dart';
import 'services/history_repository.dart';
import 'services/history_store.dart';
import 'services/image_store.dart';
import 'services/license_service.dart';
import 'services/skin_api_client.dart';
import 'theme/app_theme.dart';
import 'widgets/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting('vi');
  await initializeDateFormatting('en');

  final prefs = await AppPrefs.load();
  await ImageStore.init();

  final history = HistoryRepository(
    kIsWeb ? MemoryHistoryStore() : SqliteHistoryStore(),
  );
  final storage = await SharedPreferences.getInstance();
  final account = AccountService(
    storage: storage,
    history: history,
    prefs: prefs,
  );
  // Không chờ: màn hình tự cập nhật khi dữ liệu tải xong. Đã đăng nhập thì
  // đồng bộ với tài khoản sau khi đọc xong lịch sử trên máy.
  history.load().then((_) => account.sync()).catchError((_) {});
  // License iClever: đọc giấy phép đã lưu rồi heartbeat nền (không chờ).
  final license = LicenseService(storage: storage);
  license.load().catchError((_) {});

  runApp(
    SkinAIApp(
      prefs: prefs,
      history: history,
      api: SkinApiClient(licenseHeaders: () => license.requestHeaders),
      account: account,
      license: license,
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
    required this.license,
  });

  final AppPrefs prefs;
  final HistoryRepository history;
  final SkinApiClient api;
  final AccountService account;
  final LicenseService license;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      prefs: prefs,
      history: history,
      api: api,
      account: account,
      license: license,
      child: ListenableBuilder(
        listenable: prefs,
        builder: (context, _) {
          final code = prefs.localeCode;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppConfig.appName,
            theme: AppTheme.theme,
            locale: code == null ? null : Locale(code),
            supportedLocales: L10n.supportedLocales,
            localizationsDelegates: const [
              L10n.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            // Máy để tiếng Việt thì dùng tiếng Việt, ngôn ngữ khác dùng tiếng Anh.
            localeResolutionCallback: (device, supported) =>
                device?.languageCode == 'vi'
                ? const Locale('vi')
                : const Locale('en'),
            builder: (context, child) {
              AppLang.code = Localizations.localeOf(context).languageCode;
              return child!;
            },
            home: prefs.consentAccepted
                ? const MainShell()
                : const ConsentScreen(),
          );
        },
      ),
    );
  }
}
