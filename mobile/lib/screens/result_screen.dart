import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../models/analysis_history.dart';
import '../models/skin_condition.dart';
import '../services/image_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'camera_analysis_screen.dart';

class ResultScreen extends StatefulWidget {
  final AnalysisHistory history;

  const ResultScreen({super.key, required this.history});

  static Future<void> open(BuildContext context, AnalysisHistory history) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(history: history)),
    );
  }

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late bool _showAnnotated = widget.history.annotatedPath.isNotEmpty;

  Future<void> _delete() async {
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    final ok = await confirmDestructive(
      context,
      title: 'Xoá kết quả này?',
      message: 'Ảnh và kết quả của lần phân tích này sẽ bị xoá vĩnh viễn.',
      confirmLabel: 'Xoá',
    );
    if (!ok) return;
    await scope.history.remove(widget.history);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final history = widget.history;
    final hasAnnotated = history.annotatedPath.isNotEmpty;
    final detections = [...history.detections]
      ..sort((a, b) => b.count.compareTo(a.count));
    final when = DateFormat('dd/MM/yyyy • HH:mm').format(history.createdAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kết quả phân tích'),
        actions: [
          IconButton(
            onPressed: _delete,
            tooltip: 'Xoá kết quả này',
            icon: const Icon(LucideIcons.trash2),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WhiteCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: InteractiveViewer(
                        maxScale: 4,
                        child: ImageStore.image(
                          _showAnnotated
                              ? history.annotatedPath
                              : history.imagePath,
                          width: double.infinity,
                          fit: BoxFit.fitWidth,
                          fallback: const _MissingImage(),
                        ),
                      ),
                    ),
                    if (hasAnnotated) ...[
                      const SizedBox(height: 10),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: true,
                            label: Text('Đã đánh dấu'),
                          ),
                          ButtonSegment(value: false, label: Text('Ảnh gốc')),
                        ],
                        selected: {_showAnnotated},
                        onSelectionChanged: (s) =>
                            setState(() => _showAnnotated = s.first),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              WhiteCard(
                child: Row(
                  children: [
                    ScoreRing(score: history.score),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            history.totalIssues == 0
                                ? 'Không phát hiện vùng nào'
                                : '${history.totalIssues} vùng được phát hiện',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detections.isEmpty
                                ? when
                                : '${detections.length} loại vấn đề • $when',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (detections.isEmpty)
                const WhiteCard(
                  child: Row(
                    children: [
                      IconBadge(
                        icon: LucideIcons.checkCircle2,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'AI không tìm thấy vấn đề nào trong ảnh này. Nếu ảnh '
                          'bị tối hoặc mờ, hãy thử chụp lại ở nơi đủ sáng.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                const SectionTitle('Chi tiết phát hiện'),
                const SizedBox(height: 4),
                const Text(
                  'Bấm vào từng mục để xem gợi ý chăm sóc.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                for (final d in detections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _DetectionCard(detection: d),
                  ),
              ],
              const SizedBox(height: 4),
              const MedicalDisclaimer(),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CameraAnalysisScreen(),
                  ),
                ),
                icon: const Icon(LucideIcons.camera, size: 18),
                label: const Text('Phân tích ảnh khác'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissingImage extends StatelessWidget {
  const _MissingImage();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      color: AppColors.background,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.imageOff, size: 40, color: AppColors.faint),
          SizedBox(height: 8),
          Text(
            'Ảnh không còn trên thiết bị',
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _DetectionCard extends StatelessWidget {
  final Detection detection;

  const _DetectionCard({required this.detection});

  @override
  Widget build(BuildContext context) {
    final condition = SkinCondition.byId(detection.classId);
    final color = SkinCondition.colorFor(detection.classId);
    final name = SkinCondition.nameFor(
      detection.classId,
      fallback: detection.name,
    );

    final header = Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
        ),
        Text(
          '${detection.count} vùng',
          style: TextStyle(fontWeight: FontWeight.w900, color: color),
        ),
      ],
    );

    if (condition == null) {
      return WhiteCard(padding: const EdgeInsets.all(14), child: header);
    }

    return WhiteCard(
      padding: EdgeInsets.zero,
      child: Theme(
        // Bỏ đường kẻ mặc định của ExpansionTile.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: header,
          children: [
            Text(
              condition.description,
              style: const TextStyle(color: AppColors.text, height: 1.4),
            ),
            const SizedBox(height: 10),
            const Text(
              'Gợi ý chăm sóc',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            for (final tip in condition.tips)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(LucideIcons.check, size: 14, color: color),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: const TextStyle(
                          color: AppColors.muted,
                          height: 1.4,
                        ),
                      ),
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

/// Vòng tròn hiển thị điểm da (0–100) kèm xếp loại.
class ScoreRing extends StatelessWidget {
  final int score;
  final double size;

  const ScoreRing({super.key, required this.score, this.size = 96});

  @override
  Widget build(BuildContext context) {
    final grade = ScoreGrade.of(score);
    return Semantics(
      label: 'Điểm da $score trên 100, xếp loại ${grade.label}',
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(score / 100, grade.color),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: size * 0.3,
                  fontWeight: FontWeight.w900,
                  color: grade.color,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                grade.label,
                style: TextStyle(
                  fontSize: size * 0.115,
                  fontWeight: FontWeight.w700,
                  color: grade.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color color;

  _RingPainter(this.fraction, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.line;
    final value = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(arcRect, 0, 2 * math.pi, false, track);
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0.0, 1.0),
      false,
      value,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color;
}
