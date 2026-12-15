import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_theme.dart';

/// Nền gradient xanh ở đầu trang. Chiều cao theo nội dung nên không bị tràn
/// khi người dùng tăng cỡ chữ hệ thống.
class BlueHeader extends StatelessWidget {
  final Widget child;
  final double bottomPadding;

  const BlueHeader({super.key, required this.child, this.bottomPadding = 18});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipRect(
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned(right: -50, top: -60, child: _circle(200, 0.12)),
          Positioned(right: 40, top: 40, child: _circle(120, 0.10)),
          Padding(
            padding: EdgeInsets.fromLTRB(18, top + 20, 18, bottomPadding),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ],
      ),
    );
  }

  static Widget _circle(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Bố cục chung cho các tab: tiêu đề trên nền xanh, nội dung là các thẻ trắng
/// chờm lên phần nền.
class TabPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const TabPage({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          BlueHeader(
            bottomPadding: 50,
            child: Center(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -26),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
    final radius = BorderRadius.circular(18);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            color: Color(0x11000000),
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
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
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppColors.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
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
    return Row(
      children: [
        StatItem(value: '$total', label: 'Lần phân tích'),
        StatItem(
          value: averageScore?.toString() ?? '–',
          label: 'Điểm TB',
          valueColor: AppColors.primary,
        ),
        StatItem(
          value: diff == null ? '–' : (diff > 0 ? '+$diff' : '$diff'),
          label: 'So với lần trước',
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
      icon: Icon(icon ?? LucideIcons.sparkles, size: 18),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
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
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
      ),
    );
  }
}

/// Ô vuông bo góc chứa biểu tượng, dùng ở đầu các dòng danh sách.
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
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// Ghi chú miễn trừ y khoa, hiển thị ở mọi nơi có kết quả phân tích.
class MedicalDisclaimer extends StatelessWidget {
  const MedicalDisclaimer({super.key});

  static const String text =
      'Kết quả do AI ước lượng từ ảnh, chỉ mang tính tham khảo và không thay '
      'thế chẩn đoán hay tư vấn của bác sĩ da liễu.';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, size: 18, color: Color(0xFF92400E)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Color(0xFF92400E),
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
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
          child: const Text('Huỷ'),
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
