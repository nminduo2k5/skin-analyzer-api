import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'camera_analysis_screen.dart';
import 'info_screens.dart';

class AnalyzeScreen extends StatelessWidget {
  const AnalyzeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = AppScope.of(context).history;

    return TabPage(
      title: 'Phân tích da',
      children: [
        WhiteCard(
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1220),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary, width: 2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.scanFace,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Chụp hoặc chọn một ảnh khuôn mặt rõ nét\nđể bắt đầu phân tích',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          text: 'Chụp ảnh',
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
          label: const Text('Chọn từ thư viện'),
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
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(
                icon: LucideIcons.lightbulb,
                color: AppColors.warning,
                size: 36,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mẹo để kết quả chính xác',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Chụp trong ánh sáng tự nhiên, da mộc, không dùng bộ lọc. '
                      'Bấm để xem hướng dẫn đầy đủ.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, color: AppColors.faint),
            ],
          ),
        ),
      ],
    );
  }
}
