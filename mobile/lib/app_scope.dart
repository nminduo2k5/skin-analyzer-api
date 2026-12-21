import 'package:flutter/widgets.dart';

import 'services/account_service.dart';
import 'services/app_prefs.dart';
import 'services/history_repository.dart';
import 'services/license_service.dart';
import 'services/skin_api_client.dart';

/// Cung cấp các dịch vụ dùng chung cho toàn bộ cây widget.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.prefs,
    required this.history,
    required this.api,
    required this.account,
    required this.license,
    required super.child,
  });

  final AppPrefs prefs;
  final HistoryRepository history;
  final SkinApiClient api;
  final AccountService account;
  final LicenseService license;

  static AppScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope không có trong cây widget');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      prefs != oldWidget.prefs ||
      history != oldWidget.history ||
      api != oldWidget.api ||
      account != oldWidget.account ||
      license != oldWidget.license;
}
