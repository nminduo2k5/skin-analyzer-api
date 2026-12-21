import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../services/app_prefs.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'auth_screen.dart';
import 'info_screens.dart';
import 'license_screen.dart';
import 'profile_edit_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  static String _languageLabel(L10n l10n, String? code) {
    switch (code) {
      case 'vi':
        return l10n.languageVietnamese;
      case 'en':
        return l10n.languageEnglish;
      default:
        return l10n.languageSystem;
    }
  }

  Future<void> _chooseLanguage(BuildContext context) async {
    final prefs = AppScope.of(context).prefs;
    final current = prefs.localeCode ?? '';
    // '' = theo ngôn ngữ máy; null = đóng hộp thoại, không đổi.
    final picked = await showDialog<String>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return SimpleDialog(
          title: Text(l10n.languageTitle),
          children: [
            for (final code in const ['', 'vi', 'en'])
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, code),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _languageLabel(l10n, code.isEmpty ? null : code),
                        style: TextStyle(
                          color: AppColors.text,
                          fontWeight: code == current
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (code == current)
                      const Icon(LucideIcons.check, color: AppColors.primary),
                  ],
                ),
              ),
          ],
        );
      },
    );
    if (picked == null || picked == current) return;
    await prefs.setLocaleCode(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([scope.history, scope.prefs, scope.license]),
      builder: (context, _) {
        final prefs = scope.prefs;
        final history = scope.history;
        final age = prefs.age;
        final skinType = prefs.skinType;
        final l10n = context.l10n;

        return TabPage(
          title: l10n.accountTitle,
          children: [
            WhiteCard(
              padding: const EdgeInsets.all(14),
              onTap: () => _push(context, const ProfileEditScreen()),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: AppColors.line,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.user, color: AppColors.muted),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prefs.name.isEmpty
                              ? l10n.accountProfileFallback
                              : prefs.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (skinType == null && age == null)
                          Text(
                            l10n.accountProfileHint,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (skinType != null)
                                ChipMini(
                                  text: AppPrefs.skinTypeLabel(skinType),
                                ),
                              if (age != null)
                                ChipMini(text: l10n.accountAge(age)),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const Icon(LucideIcons.chevronRight, color: AppColors.faint),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const AccountSyncCard(),
            const SizedBox(height: 12),
            WhiteCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  StatItem(
                    value: '${history.total}',
                    label: l10n.accountStatAnalyses,
                  ),
                  StatItem(
                    value: history.averageScore?.toString() ?? '–',
                    label: l10n.accountStatAverageScore,
                    valueColor: AppColors.primary,
                  ),
                  StatItem(
                    value: '${history.daysUsed}',
                    label: l10n.accountStatDaysUsed,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhiteCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (scope.license.enabled) ...[
                    AccountMenuItem(
                      icon: LucideIcons.keyRound,
                      title: l10n.licenseTitle,
                      subtitle: licenseStatusLabel(l10n, scope.license),
                      onTap: () => _push(context, const LicenseScreen()),
                    ),
                    const Divider(indent: 68),
                  ],
                  AccountMenuItem(
                    icon: LucideIcons.user2,
                    title: l10n.accountMenuProfile,
                    subtitle: l10n.accountMenuProfileSubtitle,
                    onTap: () => _push(context, const ProfileEditScreen()),
                  ),
                  const Divider(indent: 68),
                  AccountMenuItem(
                    icon: LucideIcons.shield,
                    title: l10n.accountMenuPrivacy,
                    subtitle: l10n.accountMenuPrivacySubtitle,
                    onTap: () => _push(
                      context,
                      const PrivacyInfoScreen(showDataControls: true),
                    ),
                  ),
                  const Divider(indent: 68),
                  AccountMenuItem(
                    icon: LucideIcons.camera,
                    title: l10n.accountMenuPhotoGuide,
                    subtitle: l10n.accountMenuPhotoGuideSubtitle,
                    onTap: () => _push(context, const PhotoGuideScreen()),
                  ),
                  const Divider(indent: 68),
                  AccountMenuItem(
                    icon: LucideIcons.info,
                    title: l10n.accountMenuAbout,
                    subtitle: l10n.accountMenuAboutSubtitle,
                    onTap: () => _push(context, const AboutScreen()),
                  ),
                  const Divider(indent: 68),
                  AccountMenuItem(
                    icon: LucideIcons.languages,
                    title: l10n.languageTitle,
                    subtitle: _languageLabel(l10n, prefs.localeCode),
                    onTap: () => _chooseLanguage(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class AccountMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const AccountMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              IconBadge(icon: icon),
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
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, color: AppColors.faint),
            ],
          ),
        ),
      ),
    );
  }
}
