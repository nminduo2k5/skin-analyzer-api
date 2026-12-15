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
            children: [
              BlueHeader(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _today(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      header: true,
                      child: Text(
                        name.isEmpty ? 'Xin chào!' : 'Xin chào, $name!',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Phân tích làn da của bạn hôm nay',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    WhiteCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          StatsRow(
                            total: history.total,
                            averageScore: history.averageScore,
                            improvement: history.improvement,
                          ),
                          const SizedBox(height: 12),
                          PrimaryButton(
                            text: 'Phân tích da AI',
                            icon: LucideIcons.sparkles,
                            onTap: () => CameraAnalysisScreen.open(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Tính năng'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FeatureTile(
                            icon: LucideIcons.history,
                            title: 'Lịch sử',
                            onTap: () => onOpenTab(AppTab.history),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FeatureTile(
                            icon: LucideIcons.camera,
                            title: 'Cách chụp ảnh',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PhotoGuideScreen(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FeatureTile(
                            icon: LucideIcons.shoppingBag,
                            title: 'Sản phẩm',
                            onTap: () => onOpenTab(AppTab.products),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FeatureTile(
                            icon: LucideIcons.info,
                            title: 'Về ứng dụng',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AboutScreen(),
                              ),
                            ),
                          ),
                        ),
                      ],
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
                    const SizedBox(height: 8),
                    if (latest != null)
                      RecentCard(history: latest)
                    else
                      const WhiteCard(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'Chưa có lần phân tích nào.\n'
                            'Bấm "Phân tích da AI" để bắt đầu.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                            ),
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

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: WhiteCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        onTap: onTap,
        child: Column(
          children: [
            IconBadge(icon: icon, size: 46),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
          ],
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
    final when = DateFormat('dd/MM/yyyy • HH:mm').format(history.createdAt);
    final grade = ScoreGrade.of(history.score);

    return WhiteCard(
      padding: const EdgeInsets.all(14),
      onTap: () => ResultScreen.open(context, history),
      child: Row(
        children: [
          const IconBadge(icon: LucideIcons.scanFace),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Phân tích da',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$when • ${history.totalIssues} vùng',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${history.score}',
                style: TextStyle(
                  color: grade.color,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              Text(
                grade.label,
                style: TextStyle(
                  color: grade.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
