import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'auth_screen.dart';
import 'info_screens.dart';
import 'profile_edit_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([scope.history, scope.prefs]),
      builder: (context, _) {
        final prefs = scope.prefs;
        final history = scope.history;
        final age = prefs.age;
        final skinType = prefs.skinType;

        return TabPage(
          title: 'Tài khoản',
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
                          prefs.name.isEmpty ? 'Hồ sơ của bạn' : prefs.name,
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
                          const Text(
                            'Bấm để thêm tên, loại da và năm sinh',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (skinType != null) ChipMini(text: skinType),
                              if (age != null) ChipMini(text: '$age tuổi'),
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
                  StatItem(value: '${history.total}', label: 'Phân tích'),
                  StatItem(
                    value: history.averageScore?.toString() ?? '–',
                    label: 'Điểm TB',
                    valueColor: AppColors.primary,
                  ),
                  StatItem(value: '${history.daysUsed}', label: 'Ngày dùng'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhiteCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AccountMenuItem(
                    icon: LucideIcons.user2,
                    title: 'Thông tin cá nhân',
                    subtitle: 'Tên, loại da, năm sinh',
                    onTap: () => _push(context, const ProfileEditScreen()),
                  ),
                  const Divider(indent: 68),
                  AccountMenuItem(
                    icon: LucideIcons.shield,
                    title: 'Quyền riêng tư & dữ liệu',
                    subtitle: 'Cách ảnh được xử lý, xoá dữ liệu',
                    onTap: () => _push(
                      context,
                      const PrivacyInfoScreen(showDataControls: true),
                    ),
                  ),
                  const Divider(indent: 68),
                  AccountMenuItem(
                    icon: LucideIcons.camera,
                    title: 'Hướng dẫn chụp ảnh',
                    subtitle: 'Để kết quả phân tích chính xác hơn',
                    onTap: () => _push(context, const PhotoGuideScreen()),
                  ),
                  const Divider(indent: 68),
                  AccountMenuItem(
                    icon: LucideIcons.info,
                    title: 'Về ứng dụng',
                    subtitle: 'Cách tính điểm và giới hạn của kết quả',
                    onTap: () => _push(context, const AboutScreen()),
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
