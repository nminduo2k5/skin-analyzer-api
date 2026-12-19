import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../models/analysis_history.dart';
import '../models/skin_condition.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/main_shell.dart';
import 'camera_analysis_screen.dart';
import 'info_screens.dart';
import 'result_screen.dart';

class HomeScreen extends StatelessWidget {
  /// Chuyển sang một tab khác của thanh điều hướng.
  final ValueChanged<int> onOpenTab;

  const HomeScreen({super.key, required this.onOpenTab});

  static String _today() {
    final pattern = AppLang.isEn ? 'EEEE, MMMM d' : "EEEE, d 'tháng' M";
    final text = DateFormat(pattern, AppLang.code).format(DateTime.now());
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([scope.history, scope.prefs]),
      builder: (context, _) {
        final history = scope.history;
        final name = scope.prefs.name;
        final latest = history.latest;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _today(),
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      header: true,
                      child: Text(
                        name.isEmpty
                            ? l10n.homeGreeting
                            : l10n.homeGreetingName(name),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 30,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.homeSubtitle,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SkinTodayCard(
                      latest: latest,
                      improvement: history.improvement,
                    ),
                    const SizedBox(height: 24),
                    SectionTitle(l10n.homeShortcuts),
                    const SizedBox(height: 10),
                    WhiteCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          ShortcutRow(
                            icon: LucideIcons.history,
                            title: l10n.homeShortcutHistory,
                            onTap: () => onOpenTab(AppTab.history),
                          ),
                          const Divider(indent: 52),
                          ShortcutRow(
                            icon: LucideIcons.camera,
                            title: l10n.homeShortcutPhotoGuide,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PhotoGuideScreen(),
                              ),
                            ),
                          ),
                          const Divider(indent: 52),
                          ShortcutRow(
                            icon: LucideIcons.shoppingBag,
                            title: l10n.homeShortcutProducts,
                            onTap: () => onOpenTab(AppTab.products),
                          ),
                          const Divider(indent: 52),
                          ShortcutRow(
                            icon: LucideIcons.info,
                            title: l10n.homeShortcutAbout,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AboutScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: SectionTitle(l10n.homeRecent)),
                        if (latest != null)
                          TextButton(
                            onPressed: () => onOpenTab(AppTab.history),
                            child: Text(l10n.homeSeeAll),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (latest != null)
                      RecentCard(history: latest)
                    else
                      WhiteCard(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.homeEmptyRecent,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.muted,
                            height: 1.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Thẻ "làn da hôm nay": điểm lần gần nhất và nút soi da.
class _SkinTodayCard extends StatelessWidget {
  final AnalysisHistory? latest;
  final int? improvement;

  const _SkinTodayCard({required this.latest, required this.improvement});

  @override
  Widget build(BuildContext context) {
    final h = latest;
    final diff = improvement;
    final l10n = context.l10n;
    return WhiteCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (h == null)
            Text(
              l10n.homeIntro,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            )
          else
            Row(
              children: [
                ScoreRing(score: h.score, size: 104),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        h.totalIssues == 0
                            ? l10n.homeNoIssues
                            : l10n.homeAreasToCare(h.totalIssues),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.homeLastScan(relativeDay(l10n, h.createdAt)),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      if (diff != null && diff != 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          diff > 0
                              ? l10n.homeScoreUp(diff)
                              : l10n.homeScoreDown(-diff),
                          style: TextStyle(
                            fontSize: 13,
                            color: diff > 0
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: l10n.homeScanNow,
            icon: LucideIcons.camera,
            onTap: () => CameraAnalysisScreen.open(context),
          ),
        ],
      ),
    );
  }
}

/// "hôm nay, 12:57", "hôm qua, 08:20" hoặc "13/12, 08:20".
String relativeDay(L10n l10n, DateTime at) {
  final now = DateTime.now();
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(at.year, at.month, at.day)).inDays;
  final time = DateFormat('HH:mm', AppLang.code).format(at);
  if (days == 0) return l10n.homeTodayAt(time);
  if (days == 1) return l10n.homeYesterdayAt(time);
  final date = DateFormat(
    AppLang.isEn ? 'MMM d' : 'dd/MM',
    AppLang.code,
  ).format(at);
  return '$date, $time';
}

class ShortcutRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ShortcutRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 15)),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: AppColors.faint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RecentCard extends StatelessWidget {
  final AnalysisHistory history;

  const RecentCard({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final grade = ScoreGrade.of(history.score);
    final l10n = context.l10n;
    final when = relativeDay(l10n, history.createdAt);

    return WhiteCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: () => ResultScreen.open(context, history),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeRecentTitle,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  '${when[0].toUpperCase()}${when.substring(1)} • '
                  '${l10n.homeAreaCount(history.totalIssues)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${history.score}',
                style: const TextStyle(
                  fontFamily: AppFonts.display,
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  color: AppColors.text,
                ),
              ),
              Text(
                grade.label,
                style: TextStyle(color: grade.color, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
