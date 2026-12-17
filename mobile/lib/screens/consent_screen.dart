import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_config.dart';
import '../app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'info_screens.dart';

/// Màn hình đầu tiên: giải thích ảnh được xử lý thế nào và xin sự đồng ý
/// trước khi bất kỳ ảnh nào rời khỏi thiết bị.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const IconBadge(icon: LucideIcons.scanFace, size: 64),
                    const SizedBox(height: 20),
                    const Text(
                      'Chào mừng đến với ${AppConfig.appName}',
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Chụp một tấm ảnh, AI sẽ đánh dấu các vấn đề da và giúp '
                      'bạn theo dõi thay đổi theo thời gian.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const _Point(
                      icon: LucideIcons.cloud,
                      title: 'Ảnh được gửi lên máy chủ để phân tích',
                      body:
                          'Ảnh bạn chọn sẽ được tải lên máy chủ của chúng tôi '
                          'để AI xử lý và trả kết quả.',
                    ),
                    const _Point(
                      icon: LucideIcons.lock,
                      title: 'Lịch sử chỉ lưu trên máy bạn',
                      body:
                          'Ảnh và kết quả các lần phân tích nằm trong bộ nhớ '
                          'của ứng dụng. Bạn có thể xoá bất cứ lúc nào.',
                    ),
                    const _Point(
                      icon: LucideIcons.stethoscope,
                      title: 'Không phải chẩn đoán y khoa',
                      body: MedicalDisclaimer.text,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrivacyInfoScreen(),
                          ),
                        ),
                        child: const Text('Đọc chi tiết về quyền riêng tư'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  CheckboxListTile(
                    value: _agreed,
                    onChanged: (v) => setState(() => _agreed = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Tôi đồng ý gửi ảnh của mình lên máy chủ để phân tích '
                      'và hiểu rằng kết quả chỉ mang tính tham khảo.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _agreed
                        ? () => AppScope.of(context).prefs.acceptConsent()
                        : null,
                    child: const Text('Bắt đầu'),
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

class _Point extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _Point({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, size: 40),
          const SizedBox(width: 14),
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
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(color: AppColors.muted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
