import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'camera_analysis_screen.dart';
import 'info_screens.dart';

class AnalyzeScreen extends StatelessWidget {
  const AnalyzeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = AppScope.of(context).history;
    final l10n = context.l10n;

    return TabPage(
      title: l10n.analyzeTitle,
      children: [
        WhiteCard(
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.primary, width: 1.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.scanFace,
                    color: AppColors.primary,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.analyzePrompt,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.text, height: 1.45),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          text: l10n.analyzeTakePhoto,
          icon: LucideIcons.camera,
          onTap: () => CameraAnalysisScreen.open(
            context,
            initialSource: ImageSource.camera,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => CameraAnalysisScreen.open(
            context,
            initialSource: ImageSource.gallery,
          ),
          icon: const Icon(LucideIcons.image, size: 18),
          label: Text(l10n.analyzePickGallery),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: history,
          builder: (context, _) => WhiteCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: StatsRow(
              total: history.total,
              averageScore: history.averageScore,
              improvement: history.improvement,
            ),
          ),
        ),
        const SizedBox(height: 12),
        WhiteCard(
          padding: const EdgeInsets.all(14),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PhotoGuideScreen()),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBadge(
                icon: LucideIcons.lightbulb,
                color: AppColors.warning,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.analyzeTipsTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.analyzeTipsBody,
                      style: const TextStyle(
                        color: AppColors.muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, color: AppColors.faint),
            ],
          ),
        ),
      ],
    );
  }
}
