import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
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
    final text = DateFormat("EEEE, d 'tháng' M", 'vi').format(DateTime.now());
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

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
                        name.isEmpty ? 'Chào bạn' : 'Chào $name',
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
                    const Text(
                      'Hôm nay làn da của bạn thế nào?',
                      style: TextStyle(color: AppColors.muted),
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
                    const SectionTitle('Lối tắt'),
                    const SizedBox(height: 10),
                    WhiteCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          ShortcutRow(
                            icon: LucideIcons.history,
                            title: 'Lịch sử',
                            onTap: () => onOpenTab(AppTab.history),
                          ),
                          const Divider(indent: 52),
                          ShortcutRow(
                            icon: LucideIcons.camera,
                            title: 'Cách chụp ảnh',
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
                            title: 'Sản phẩm',
                            onTap: () => onOpenTab(AppTab.products),
                          ),
                          const Divider(indent: 52),
                          ShortcutRow(
                            icon: LucideIcons.info,
                            title: 'Về ứng dụng',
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
                        const Expanded(child: SectionTitle('Gần đây')),
                        if (latest != null)
                          TextButton(
                            onPressed: () => onOpenTab(AppTab.history),
                            child: const Text('Xem tất cả'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (latest != null)
                      RecentCard(history: latest)
                    else
                      const WhiteCard(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Chưa có lần phân tích nào.\n'
                          'Bấm "Soi da ngay" để bắt đầu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted, height: 1.5),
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
    return WhiteCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (h == null)
            const Text(
              'Chụp một tấm ảnh khuôn mặt để biết làn da của bạn đang cần '
              'chăm sóc ở đâu.',
              style: TextStyle(color: AppColors.muted, height: 1.5),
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
                            ? 'Không thấy vấn đề nào'
                            : '${h.totalIssues} vùng cần chăm sóc',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lần soi gần nhất ${relativeDay(h.createdAt)}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      if (diff != null && diff != 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          diff > 0
                              ? 'Tăng $diff điểm so với lần trước'
                              : 'Giảm ${-diff} điểm so với lần trước',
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
            text: 'Soi da ngay',
            icon: LucideIcons.camera,
            onTap: () => CameraAnalysisScreen.open(context),
          ),
        ],
      ),
    );
  }
}

/// "hôm nay, 12:57", "hôm qua, 08:20" hoặc "13/12, 08:20".
String relativeDay(DateTime at) {
  final now = DateTime.now();
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(at.year, at.month, at.day)).inDays;
  final time = DateFormat('HH:mm').format(at);
  if (days == 0) return 'hôm nay, $time';
  if (days == 1) return 'hôm qua, $time';
  return '${DateFormat('dd/MM').format(at)}, $time';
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
    final when = relativeDay(history.createdAt);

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
                  'Phân tích da',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  '${when[0].toUpperCase()}${when.substring(1)} • '
                  '${history.totalIssues} vùng',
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
