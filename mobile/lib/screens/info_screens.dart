import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_config.dart';
import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class _InfoSection extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String body;

  const _InfoSection({
    this.icon,
    this.leading,
    required this.title,
    required this.body,
  }) : assert(icon != null || leading != null);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WhiteCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leading ?? IconBadge(icon: icon!, size: 40),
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
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: const TextStyle(color: AppColors.muted, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quyền riêng tư và quản lý dữ liệu.
///
/// LƯU Ý TRƯỚC KHI PHÁT HÀNH: nội dung dưới đây mô tả đúng cách ứng dụng và
/// máy chủ hiện tại hoạt động, nhưng chưa phải chính sách pháp lý. Bộ phận
/// pháp chế cần duyệt và bổ sung thông tin liên hệ của công ty.
class PrivacyInfoScreen extends StatelessWidget {
  /// Hiện các nút xoá dữ liệu (khi mở từ tab Tài khoản).
  final bool showDataControls;

  const PrivacyInfoScreen({super.key, this.showDataControls = false});

  Future<void> _deleteHistory(BuildContext context) async {
    final scope = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.infoDeleteHistoryTitle,
      message: scope.account.isSignedIn
          ? l10n.infoDeleteHistoryMessageSignedIn
          : l10n.infoDeleteHistoryMessageLocal,
      confirmLabel: l10n.infoDeleteHistoryConfirm,
    );
    if (!ok) return;
    await scope.history.clear();
    messenger.showSnackBar(SnackBar(content: Text(l10n.infoDeleteHistoryDone)));
  }

  Future<void> _deleteEverything(BuildContext context) async {
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.infoDeleteAllTitle,
      message: l10n.infoDeleteAllMessage,
      confirmLabel: l10n.infoDeleteAllConfirm,
    );
    if (!ok) return;
    await scope.history.clear();
    if (scope.account.isSignedIn) {
      try {
        await scope.account.sync();
      } catch (_) {
        // Không có mạng: vẫn xoá trên máy và đăng xuất.
      }
      await scope.account.logout();
    }
    navigator.popUntil((route) => route.isFirst);
    await scope.prefs.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.infoPrivacyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoSection(
            icon: LucideIcons.cloud,
            title: l10n.infoPrivacyProcessingTitle,
            body: l10n.infoPrivacyProcessingBody,
          ),
          _InfoSection(
            icon: LucideIcons.lock,
            title: l10n.infoPrivacyDeviceTitle,
            body: l10n.infoPrivacyDeviceBody,
          ),
          _InfoSection(
            icon: LucideIcons.user,
            title: l10n.infoPrivacyAccountTitle,
            body: l10n.infoPrivacyAccountBody,
          ),
          _InfoSection(
            icon: LucideIcons.camera,
            title: l10n.infoPrivacyPermissionsTitle,
            body: l10n.infoPrivacyPermissionsBody,
          ),
          _InfoSection(
            icon: LucideIcons.stethoscope,
            title: l10n.infoPrivacyLimitsTitle,
            body: l10n.commonMedicalDisclaimer,
          ),
          if (showDataControls) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _deleteHistory(context),
              icon: const Icon(LucideIcons.trash2, size: 18),
              label: Text(l10n.infoDeleteHistoryButton),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _deleteEverything(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              icon: const Icon(LucideIcons.shield, size: 18),
              label: Text(l10n.infoDeleteAllButton),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class PhotoGuideScreen extends StatelessWidget {
  const PhotoGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.infoPhotoGuideTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoSection(
            icon: LucideIcons.sun,
            title: l10n.infoPhotoLightTitle,
            body: l10n.infoPhotoLightBody,
          ),
          _InfoSection(
            icon: LucideIcons.scanFace,
            title: l10n.infoPhotoFramingTitle,
            body: l10n.infoPhotoFramingBody,
          ),
          _InfoSection(
            icon: LucideIcons.droplet,
            title: l10n.infoPhotoBareSkinTitle,
            body: l10n.infoPhotoBareSkinBody,
          ),
          _InfoSection(
            icon: LucideIcons.imageOff,
            title: l10n.infoPhotoNoFilterTitle,
            body: l10n.infoPhotoNoFilterBody,
          ),
          _InfoSection(
            icon: LucideIcons.history,
            title: l10n.infoPhotoConsistentTitle,
            body: l10n.infoPhotoConsistentBody,
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.infoAboutTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoSection(
            leading: const AppLogo(size: 40),
            title: AppConfig.appName,
            body: l10n.infoAboutAppBody,
          ),
          _InfoSection(
            icon: LucideIcons.barChart3,
            title: l10n.infoAboutScoreTitle,
            body: l10n.infoAboutScoreBody,
          ),
          _InfoSection(
            icon: LucideIcons.building,
            title: l10n.infoAboutDeveloperTitle,
            body: '${AppConfig.companyName}\n${AppConfig.companyWebsite}',
          ),
          _InfoSection(
            icon: LucideIcons.stethoscope,
            title: l10n.infoAboutNotMedicalTitle,
            body: l10n.infoAboutNotMedicalBody(l10n.commonMedicalDisclaimer),
          ),
        ],
      ),
    );
  }
}
