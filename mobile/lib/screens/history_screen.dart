import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../models/analysis_history.dart';
import '../models/skin_condition.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'camera_analysis_screen.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).history;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final items = repo.items;
        final latest = repo.latest;
        final previous = repo.previous;

        return TabPage(
          title: 'Lịch sử',
          children: [
            if (!repo.isLoaded)
              const WhiteCard(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (repo.loadError != null && items.isEmpty)
              WhiteCard(
                child: Column(
                  children: [
                    const Text(
                      'Không tải được lịch sử phân tích.',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: repo.load,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              )
            else if (items.isEmpty)
              const _EmptyHistory()
            else ...[
              if (items.length > 1) ...[
                _TrendCard(items: items),
                const SizedBox(height: 14),
              ],
              if (latest != null && previous != null) ...[
                _ComparisonCard(latest: latest, previous: previous),
                const SizedBox(height: 14),
              ],
              _HistoryList(items: items),
            ],
          ],
        );
      },
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const IconBadge(icon: LucideIcons.barChart3, size: 56),
          const SizedBox(height: 14),
          const Text(
            'Chưa có lịch sử phân tích',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.text,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Sau mỗi lần phân tích, kết quả sẽ được lưu ở đây để bạn theo dõi '
            'làn da thay đổi theo thời gian.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, height: 1.45),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Phân tích lần đầu',
            onTap: () => CameraAnalysisScreen.open(context),
          ),
        ],
      ),
    );
  }
}

/// Biểu đồ điểm của các lần phân tích gần nhất.
class _TrendCard extends StatelessWidget {
  static const _maxPoints = 12;

  final List<AnalysisHistory> items;

  const _TrendCard({required this.items});

  @override
  Widget build(BuildContext context) {
    // items: mới nhất trước → đảo lại để vẽ từ cũ đến mới.
    final recent = items.take(_maxPoints).toList().reversed.toList();
    final scores = recent.map((h) => h.score).toList();
    final fmt = DateFormat('dd/MM');

    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Xu hướng điểm da',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '${scores.length} lần gần nhất',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label:
                'Biểu đồ điểm da: từ ${scores.first} điểm ngày '
                '${fmt.format(recent.first.createdAt)} đến ${scores.last} điểm '
                'ngày ${fmt.format(recent.last.createdAt)}',
            child: SizedBox(
              height: 110,
              width: double.infinity,
              child: CustomPaint(painter: _TrendPainter(scores)),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                fmt.format(recent.first.createdAt),
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              Text(
                fmt.format(recent.last.createdAt),
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<int> scores;

  _TrendPainter(this.scores);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;

    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (final level in [0.0, 0.5, 1.0]) {
      final y = pad + h * (1 - level);
      canvas.drawLine(Offset(pad, y), Offset(pad + w, y), grid);
    }

    Offset pointAt(int i) {
      final x = scores.length == 1 ? w / 2 : w * i / (scores.length - 1);
      final y = h * (1 - scores[i].clamp(0, 100) / 100);
      return Offset(pad + x, pad + y);
    }

    final line = Path();
    for (var i = 0; i < scores.length; i++) {
      final pt = pointAt(i);
      if (i == 0) {
        line.moveTo(pt.dx, pt.dy);
      } else {
        line.lineTo(pt.dx, pt.dy);
      }
    }

    final area = Path.from(line)
      ..lineTo(pad + w, pad + h)
      ..lineTo(pad, pad + h)
      ..close();
    canvas.drawPath(
      area,
      Paint()..color = AppColors.primary.withValues(alpha: 0.08),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.primary,
    );

    final dot = Paint()..color = AppColors.primary;
    final ring = Paint()..color = Colors.white;
    for (var i = 0; i < scores.length; i++) {
      final pt = pointAt(i);
      final last = i == scores.length - 1;
      canvas.drawCircle(pt, last ? 6 : 4, ring);
      canvas.drawCircle(pt, last ? 4.5 : 2.5, dot);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) {
    if (old.scores.length != scores.length) return true;
    for (var i = 0; i < scores.length; i++) {
      if (old.scores[i] != scores[i]) return true;
    }
    return false;
  }
}

class _ComparisonCard extends StatelessWidget {
  final AnalysisHistory latest;
  final AnalysisHistory previous;

  const _ComparisonCard({required this.latest, required this.previous});

  @override
  Widget build(BuildContext context) {
    final now = {for (final d in latest.detections) d.classId: d};
    final before = {for (final d in previous.detections) d.classId: d};
    // Gộp cả hai lần để vấn đề đã hết vẫn hiện ra với số vùng bằng 0.
    final ids = {...now.keys, ...before.keys}.toList()..sort();
    final maxCount = ids.fold<int>(
      1,
      (m, id) =>
          math.max(m, math.max(now[id]?.count ?? 0, before[id]?.count ?? 0)),
    );

    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'So sánh với lần trước',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 14),
          if (ids.isEmpty)
            const Text(
              'Cả hai lần đều không phát hiện vấn đề nào.',
              style: TextStyle(color: AppColors.muted),
            )
          else
            for (final id in ids)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CompareBar(
                  label: SkinCondition.nameFor(
                    id,
                    fallback: (now[id] ?? before[id])?.name ?? '',
                  ),
                  count: now[id]?.count ?? 0,
                  diff: (now[id]?.count ?? 0) - (before[id]?.count ?? 0),
                  fraction: (now[id]?.count ?? 0) / maxCount,
                  color: SkinCondition.colorFor(id),
                ),
              ),
        ],
      ),
    );
  }
}

class CompareBar extends StatelessWidget {
  final String label;
  final int count;

  /// Số vùng lần này trừ lần trước. Âm nghĩa là da cải thiện.
  final int diff;
  final double fraction;
  final Color color;

  const CompareBar({
    super.key,
    required this.label,
    required this.count,
    required this.diff,
    required this.fraction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final diffText = diff == 0 ? 'không đổi' : (diff > 0 ? '+$diff' : '$diff');
    final diffColor = diff == 0
        ? AppColors.muted
        : (diff < 0 ? AppColors.success : AppColors.danger);

    return Semantics(
      label:
          '$label: $count vùng, '
          '${diff == 0 ? 'không đổi' : (diff > 0 ? 'tăng $diff' : 'giảm ${-diff}')} '
          'so với lần trước',
      excludeSemantics: true,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '$count vùng',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                diffText,
                style: TextStyle(fontWeight: FontWeight.w800, color: diffColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.line,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  final List<AnalysisHistory> items;

  const _HistoryList({required this.items});

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Lịch sử phân tích',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Text(
                  '${items.length} lần',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            _HistoryRow(history: items[i]),
          ],
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final AnalysisHistory history;

  const _HistoryRow({required this.history});

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd/MM/yyyy').format(history.createdAt);
    final time = DateFormat('HH:mm').format(history.createdAt);
    final grade = ScoreGrade.of(history.score);

    return InkWell(
      onTap: () => ResultScreen.open(context, history),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: grade.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${history.score}',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: grade.color,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${history.totalIssues} vùng • $time • ${grade.label}',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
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
    );
  }
}
