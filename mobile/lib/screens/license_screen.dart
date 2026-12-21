import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_config.dart';
import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../services/license_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Mở màn hình bản quyền. Trả về true nếu sau đó đã được phép phân tích.
Future<bool> openLicenseScreen(BuildContext context) async {
  final license = AppScope.of(context).license;
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const LicenseScreen()),
  );
  return license.canAnalyze;
}

/// Nhãn trạng thái ngắn, dùng ở tab Tài khoản.
String licenseStatusLabel(L10n l10n, LicenseService license) {
  final e = license.entitlement;
  switch (license.status) {
    case LicenseStatus.disabled:
      return '';
    case LicenseStatus.none:
      return l10n.licenseStatusNone;
    case LicenseStatus.expired:
      return l10n.licenseStatusExpired;
    case LicenseStatus.needsRefresh:
      return l10n.licenseStatusRefresh;
    case LicenseStatus.active:
      final head = e!.isTrial
          ? l10n.licenseStatusTrial
          : l10n.licenseStatusActive;
      final until = e.expiresAt;
      return until == null
          ? '$head · ${l10n.licenseLifetime}'
          : '$head · ${l10n.licenseExpires(_formatDate(context: l10n, at: until))}';
  }
}

String _formatDate({required L10n context, required DateTime at}) =>
    DateFormat.yMd(context.localeName).format(at.toLocal());

class LicenseScreen extends StatefulWidget {
  const LicenseScreen({super.key});

  @override
  State<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends State<LicenseScreen> {
  final _keyController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() => _error = null);
    try {
      await action();
      if (!mounted) return;
      _keyController.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
      final license = AppScope.of(context).license;
      // Vào đây từ màn phân tích: quay lại để phân tích tiếp.
      if (license.canAnalyze && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } on LicenseException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final license = AppScope.of(context).license;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.licenseTitle)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: license,
          builder: (context, _) {
            final status = license.status;
            final e = license.entitlement;
            final busy = license.busy;
            final hasLicense = e != null && status != LicenseStatus.none;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (hasLicense)
                  _StatusCard(license: license)
                else
                  Text(
                    l10n.licenseIntro,
                    style: const TextStyle(color: AppColors.text, height: 1.45),
                  ),
                if (status == LicenseStatus.needsRefresh ||
                    (hasLicense && status == LicenseStatus.active)) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => _run(license.refresh, l10n.licenseRefreshed),
                    icon: const Icon(LucideIcons.refreshCw, size: 18),
                    label: Text(l10n.licenseRefresh),
                  ),
                ],
                if (!hasLicense) ...[
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () => _run(
                            license.startTrial,
                            l10n.licenseTrialStarted,
                          ),
                    icon: const Icon(LucideIcons.gift, size: 18),
                    label: Text(l10n.licenseTrialButton),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.licenseTrialNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SectionTitle(
                  hasLicense ? l10n.licenseNewKeyTitle : l10n.licenseKeyLabel,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _keyController,
                  enabled: !busy,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: l10n.licenseKeyLabel,
                    hintText: l10n.licenseKeyHint,
                  ),
                  onSubmitted: (_) => _activate(license, l10n),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: busy ? null : () => _activate(license, l10n),
                  child: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.licenseActivate),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  l10n.licenseBuyHint(AppConfig.licenseContactUrl),
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.licenseDataNote,
                  style: const TextStyle(color: AppColors.faint, fontSize: 12),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _activate(LicenseService license, L10n l10n) {
    final key = _keyController.text;
    _run(() => license.activateKey(key), l10n.licenseActivated);
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.license});

  final LicenseService license;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final e = license.entitlement!;
    final status = license.status;
    final ok = status == LicenseStatus.active;
    final title = switch (status) {
      LicenseStatus.expired => l10n.licenseStatusExpired,
      LicenseStatus.needsRefresh => l10n.licenseStatusRefresh,
      _ => e.isTrial ? l10n.licenseStatusTrial : l10n.licenseStatusActive,
    };
    final until = e.expiresAt;

    return WhiteCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ok ? LucideIcons.badgeCheck : LucideIcons.alertCircle,
            color: ok ? AppColors.success : AppColors.warning,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                if (e.planLabel.isNotEmpty)
                  _line(l10n.licensePlan(e.planLabel)),
                _line(
                  until == null
                      ? l10n.licenseLifetime
                      : l10n.licenseExpires(
                          _formatDate(context: l10n, at: until),
                        ),
                ),
                if (!e.isTrial && e.key.isNotEmpty)
                  _line(l10n.licenseKeyShown(e.maskedKey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String text) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(text, style: const TextStyle(color: AppColors.muted)),
  );
}
