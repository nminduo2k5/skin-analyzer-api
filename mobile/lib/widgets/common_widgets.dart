import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// Đầu trang: nền trơn, tiêu đề lớn căn trái. Chiều cao theo nội dung nên
/// không bị tràn khi người dùng tăng cỡ chữ hệ thống.
class PageHeader extends StatelessWidget {
  final Widget child;
  final double bottomPadding;

  const PageHeader({super.key, required this.child, this.bottomPadding = 16});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, top + 20, 20, bottomPadding),
      child: SizedBox(width: double.infinity, child: child),
    );
  }
}

/// Tiêu đề lớn của một trang (chữ có chân).
class PageTitle extends StatelessWidget {
  final String text;
  final String? subtitle;

  const PageTitle(this.text, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(text, style: Theme.of(context).textTheme.headlineMedium),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(color: AppColors.muted, height: 1.4),
          ),
        ],
      ],
    );
  }
}

/// Bố cục chung cho các tab: tiêu đề lớn, nội dung là các thẻ bên dưới.
class TabPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const TabPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(child: PageTitle(title, subtitle: subtitle)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ nền trắng, viền mảnh, không đổ bóng.
class WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const WhiteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.line),
    );
    return Material(
      color: AppColors.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const StatItem({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        label: '$label: $value',
        excludeSemantics: true,
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ba chỉ số tổng quan, dùng lại ở nhiều màn hình.
class StatsRow extends StatelessWidget {
  final int total;
  final int? averageScore;
  final int? improvement;

  const StatsRow({
    super.key,
    required this.total,
    required this.averageScore,
    required this.improvement,
  });

  @override
  Widget build(BuildContext context) {
    final diff = improvement;
    final l10n = context.l10n;
    return Row(
      children: [
        StatItem(value: '$total', label: l10n.commonStatTotal),
        StatItem(
          value: averageScore?.toString() ?? '–',
          label: l10n.commonStatAverage,
        ),
        StatItem(
          value: diff == null ? '–' : (diff > 0 ? '+$diff' : '$diff'),
          label: l10n.commonStatChange,
          valueColor: diff == null || diff == 0
              ? AppColors.text
              : (diff > 0 ? AppColors.success : AppColors.danger),
        ),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final IconData? icon;

  /// null nghĩa là nút bị vô hiệu hoá.
  final VoidCallback? onTap;

  const PrimaryButton({super.key, required this.text, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon ?? LucideIcons.camera, size: 18),
      label: Text(text),
    );
  }
}

class ChipMini extends StatelessWidget {
  final String text;

  const ChipMini({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
    );
  }
}

/// Ô tròn nền nhạt chứa biểu tượng, dùng ở đầu các dòng danh sách.
/// Logo Clever Skincare (tạo bằng `scripts/gen_icons.py`).
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.225);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.line),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          'assets/icon/logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          semanticLabel: context.l10n.commonLogoLabel,
        ),
      ),
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const IconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color == AppColors.primary
            ? AppColors.tint
            : color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: size * 0.48),
    );
  }
}

/// Ghi chú miễn trừ y khoa, hiển thị ở mọi nơi có kết quả phân tích.
class MedicalDisclaimer extends StatelessWidget {
  const MedicalDisclaimer({super.key});

  /// Bản tiếng Việt cố định, giữ để tương thích; giao diện nên dùng
  /// `context.l10n.commonMedicalDisclaimer` để hiển thị theo ngôn ngữ.
  static const String text =
      'Kết quả do AI ước lượng từ ảnh, chỉ mang tính tham khảo và không thay '
      'thế chẩn đoán hay tư vấn của bác sĩ da liễu.';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.info, size: 18, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.commonMedicalDisclaimer,
              style: const TextStyle(
                color: AppColors.warning,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hỏi xác nhận trước một thao tác không hoàn tác được.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
