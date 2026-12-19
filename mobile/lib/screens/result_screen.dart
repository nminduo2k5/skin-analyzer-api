import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../data/product_catalog.dart';
import '../l10n/l10n.dart';
import '../models/analysis_history.dart';
import '../models/skin_condition.dart';
import '../services/image_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'camera_analysis_screen.dart';
import 'products_screen.dart';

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
  bool _saving = false;

  /// Lưu ảnh đang hiển thị (đã đánh dấu hoặc ảnh gốc) về máy.
  Future<void> _saveImage() async {
    if (_saving) return;
    final history = widget.history;
    final key = _showAnnotated ? history.annotatedPath : history.imagePath;
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(history.createdAt);
    final kind = _showAnnotated ? 'danh-dau' : 'goc';
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    String message;
    try {
      await ImageStore.exportToDevice(
        key,
        fileName: 'clever-skincare_${stamp}_$kind.jpg',
      );
      message = kIsWeb
          ? l10n.resultSavedWeb
          : l10n.resultSavedAlbum(ImageStore.exportAlbum);
    } on ImageExportException catch (e) {
      message = e.message;
    } catch (_) {
      message = l10n.resultSaveFailed;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _delete() async {
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.resultDeleteTitle,
      message: l10n.resultDeleteMessage,
      confirmLabel: l10n.resultDeleteConfirm,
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
    final when = DateFormat(
      'dd/MM/yyyy • HH:mm',
      AppLang.code,
    ).format(history.createdAt);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.resultTitle),
        actions: [
          if (history.hasImage)
            IconButton(
              onPressed: _saving ? null : _saveImage,
              tooltip: l10n.resultSaveImageTooltip,
              icon: const Icon(LucideIcons.download),
            ),
          IconButton(
            onPressed: _delete,
            tooltip: l10n.resultDeleteTooltip,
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
                          fallback: _MissingImage(
                            fromOtherDevice: !history.hasImage,
                          ),
                        ),
                      ),
                    ),
                    if (hasAnnotated) ...[
                      const SizedBox(height: 10),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: true,
                            label: Text(l10n.resultAnnotatedSegment),
                          ),
                          ButtonSegment(
                            value: false,
                            label: Text(l10n.resultOriginalSegment),
                          ),
                        ],
                        selected: {_showAnnotated},
                        onSelectionChanged: (s) =>
                            setState(() => _showAnnotated = s.first),
                      ),
                    ],
                    if (history.hasImage) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: _saving ? null : _saveImage,
                          icon: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(LucideIcons.download, size: 18),
                          label: Text(
                            _showAnnotated
                                ? l10n.resultSaveAnnotated
                                : l10n.resultSaveOriginal,
                          ),
                        ),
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
                                ? l10n.resultNoAreas
                                : l10n.resultAreasDetected(history.totalIssues),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detections.isEmpty
                                ? when
                                : l10n.resultIssueTypes(
                                    detections.length,
                                    when,
                                  ),
                            style: const TextStyle(
                              color: AppColors.muted,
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
                WhiteCard(
                  child: Row(
                    children: [
                      const IconBadge(
                        icon: LucideIcons.checkCircle2,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.resultNoIssuesBody,
                          style: const TextStyle(
                            color: AppColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                SectionTitle(l10n.resultDetailsTitle),
                const SizedBox(height: 4),
                Text(
                  l10n.resultDetailsHint,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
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
                label: Text(l10n.resultAnalyzeAnother),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissingImage extends StatelessWidget {
  /// Kết quả tải về từ tài khoản: ảnh chỉ nằm trên máy đã chụp.
  final bool fromOtherDevice;

  const _MissingImage({this.fromOtherDevice = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.imageOff, size: 40, color: AppColors.faint),
          const SizedBox(height: 8),
          Text(
            fromOtherDevice
                ? context.l10n.resultImageOtherDevice
                : context.l10n.resultImageMissing,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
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
    final l10n = context.l10n;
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
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ),
        Text(
          l10n.resultAreaCount(detection.count),
          style: const TextStyle(color: AppColors.muted),
        ),
      ],
    );

    if (condition == null) {
      return WhiteCard(padding: const EdgeInsets.all(14), child: header);
    }
    final products = productsFor(detection.classId);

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
            const SizedBox(height: 14),
            _AdviceGroup(
              icon: LucideIcons.sun,
              title: l10n.resultHabitsTitle,
              items: condition.lifestyle,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            _AdviceGroup(
              icon: LucideIcons.droplets,
              title: l10n.resultDailyCareTitle,
              items: condition.care,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warningTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.stethoscope,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: l10n.resultSeeDoctorLabel,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(text: condition.seeDoctor),
                        ],
                      ),
                      style: const TextStyle(
                        color: AppColors.warning,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (products.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                l10n.resultProductsTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              const ProductNote(),
              const SizedBox(height: 8),
              for (final product in products)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ProductTile(product: product),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Một nhóm lời khuyên có tiêu đề và danh sách gạch đầu dòng.
class _AdviceGroup extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;
  final Color color;

  const _AdviceGroup({
    required this.icon,
    required this.title,
    required this.items,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final item in items)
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
                    item,
                    style: const TextStyle(color: AppColors.muted, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
      ],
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
      label: context.l10n.resultScoreSemantics(score, grade.label),
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(score / 100, AppColors.primary),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: size * 0.36,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                  height: 1,
                ),
              ),
              SizedBox(height: size * 0.03),
              Text(
                grade.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: (size * 0.115).clamp(11.0, 14.0),
                  fontWeight: FontWeight.w500,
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
    final stroke = (size.width * 0.05).clamp(3.0, 6.0);
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.tint;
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
