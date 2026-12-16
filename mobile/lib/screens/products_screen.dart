import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../data/product_catalog.dart';
import '../models/skin_condition.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).history;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final latest = repo.latest;
        final detected = {
          for (final d in latest?.detections ?? const []) d.classId,
        };

        // Sản phẩm khớp với vấn đề vừa phát hiện lên trước.
        final matched = <Product>[];
        final others = <Product>[];
        for (final product in productCatalog) {
          (product.forClassIds.any(detected.contains) ? matched : others).add(
            product,
          );
        }

        return TabPage(
          title: 'Sản phẩm',
          children: [
            _Banner(
              title: matched.isNotEmpty
                  ? 'Gợi ý cho làn da của bạn'
                  : 'Sản phẩm chăm sóc da',
              subtitle: latest == null
                  ? 'Hãy phân tích da để nhận gợi ý phù hợp với bạn'
                  : (matched.isNotEmpty
                        ? 'Dựa trên lần phân tích gần nhất của bạn'
                        : 'Lần phân tích gần nhất không có vấn đề cần gợi ý riêng'),
            ),
            const SizedBox(height: 12),
            const PartnerNote(),
            if (matched.isNotEmpty) ...[
              const SizedBox(height: 14),
              const SectionTitle('Phù hợp với kết quả của bạn'),
              const SizedBox(height: 10),
              for (final product in matched)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ProductTile(
                    product: product,
                    matchedNames: [
                      for (final id in product.forClassIds)
                        if (detected.contains(id)) SkinCondition.nameFor(id),
                    ],
                  ),
                ),
            ],
            if (others.isNotEmpty) ...[
              const SizedBox(height: 14),
              SectionTitle(
                matched.isEmpty ? 'Chăm sóc cơ bản' : 'Sản phẩm khác',
              ),
              const SizedBox(height: 10),
              for (final product in others)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ProductTile(product: product),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Banner({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          // Đủ đậm để chữ trắng đạt tương phản.
          colors: [Color(0xFFD9480F), Color(0xFFC2410C)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            color: Color(0x22000000),
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class ProductTile extends StatelessWidget {
  final Product product;

  /// Tên các vấn đề da mà sản phẩm này khớp với kết quả của người dùng.
  final List<String> matchedNames;

  const ProductTile({
    super.key,
    required this.product,
    this.matchedNames = const [],
  });

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(LucideIcons.shoppingBag, color: AppColors.muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const PartnerBadge(),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        product.partner,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  product.desc,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.price,
                  style: const TextStyle(
                    color: Color(0xFFC2410C),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (matchedNames.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final name in matchedNames) ChipMini(text: name),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Nhãn cho biết đây là sản phẩm của đối tác hợp tác (minh bạch quảng cáo).
class PartnerBadge extends StatelessWidget {
  const PartnerBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDD5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        'Đối tác',
        style: TextStyle(
          color: Color(0xFF9A3412),
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Giải thích nguồn gốc sản phẩm gợi ý.
class PartnerNote extends StatelessWidget {
  const PartnerNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      productCatalogIsSample
          ? 'Danh mục đang được cập nhật: các sản phẩm dưới đây là dữ liệu mẫu.'
          : 'Sản phẩm do các đối tác hợp tác với Clever Skincare cung cấp. '
                'Hãy thử trên một vùng da nhỏ trước khi dùng.',
      style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
    );
  }
}
