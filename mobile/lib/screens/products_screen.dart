import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../data/product_catalog.dart';
import '../l10n/l10n.dart';
import '../models/skin_condition.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

/// Bộ lọc: null = tất cả, -1 = chăm sóc cơ bản, 0..7 = class_id.
const int _basicFilter = -1;

class _ProductsScreenState extends State<ProductsScreen> {
  int? _filter;

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).history;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final l10n = context.l10n;
        final latest = repo.latest;
        final detected = <int>{
          for (final d in latest?.detections ?? const []) d.classId,
        };

        List<String> matchedNames(Product product) => [
          for (final id in product.forClassIds)
            if (detected.contains(id)) SkinCondition.nameFor(id),
        ];

        Widget tile(Product product) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ProductTile(
            product: product,
            matchedNames: matchedNames(product),
          ),
        );

        final filter = _filter;
        final List<Widget> list;
        if (filter == null) {
          // Sản phẩm khớp với vấn đề vừa phát hiện lên trước.
          final matched = <Product>[];
          final others = <Product>[];
          for (final product in productCatalog) {
            (product.forClassIds.any(detected.contains) ? matched : others).add(
              product,
            );
          }
          list = [
            if (matched.isNotEmpty) ...[
              SectionTitle(l10n.productsMatchedTitle),
              const SizedBox(height: 10),
              for (final product in matched) tile(product),
              const SizedBox(height: 4),
            ],
            if (others.isNotEmpty) ...[
              SectionTitle(
                matched.isEmpty
                    ? l10n.productsAllTitle
                    : l10n.productsOthersTitle,
              ),
              const SizedBox(height: 10),
              for (final product in others) tile(product),
            ],
          ];
        } else {
          final products = filter == _basicFilter
              ? [
                  for (final p in productCatalog)
                    if (p.forClassIds.isEmpty) p,
                ]
              : productsFor(filter, limit: productCatalog.length);
          list = [
            SectionTitle(
              filter == _basicFilter
                  ? l10n.productsBasicCareTitle
                  : l10n.productsForCondition(
                      SkinCondition.nameFor(filter).toLowerCase(),
                    ),
            ),
            const SizedBox(height: 10),
            for (final product in products) tile(product),
          ];
        }

        return TabPage(
          title: l10n.productsTitle,
          children: [
            _Banner(
              title: detected.isNotEmpty
                  ? l10n.productsBannerTitleMatched
                  : l10n.productsBannerTitleDefault,
              subtitle: latest == null
                  ? l10n.productsBannerSubtitleNoAnalysis
                  : (detected.isNotEmpty
                        ? l10n.productsBannerSubtitleMatched
                        : l10n.productsBannerSubtitleNoIssues),
            ),
            const SizedBox(height: 12),
            const ProductNote(),
            const SizedBox(height: 14),
            _FilterBar(
              selected: filter,
              detected: detected,
              onSelected: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 16),
            ...list,
          ],
        );
      },
    );
  }
}

/// Hàng nút lọc theo vấn đề da, cuộn ngang.
class _FilterBar extends StatelessWidget {
  final int? selected;
  final Set<int> detected;
  final ValueChanged<int?> onSelected;

  const _FilterBar({
    required this.selected,
    required this.detected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Vấn đề vừa phát hiện đứng trước.
    final ids = [
      for (final c in SkinCondition.all)
        if (detected.contains(c.classId)) c.classId,
      for (final c in SkinCondition.all)
        if (!detected.contains(c.classId)) c.classId,
    ];
    Widget chip(String label, int? value) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected == value,
        showCheckmark: false,
        onSelected: (_) => onSelected(value),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: BorderSide(
          color: selected == value ? AppColors.primary : AppColors.line,
        ),
        labelStyle: TextStyle(
          color: selected == value ? Colors.white : AppColors.text,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        shape: const StadiumBorder(),
      ),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          chip(context.l10n.productsFilterAll, null),
          for (final id in ids) chip(SkinCondition.nameFor(id), id),
          chip(context.l10n.productsFilterBasic, _basicFilter),
        ],
      ),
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              color: AppColors.text,
              fontSize: 19,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.muted, height: 1.45),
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
            width: 76,
            height: 76,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Image.asset(
              product.image,
              fit: BoxFit.contain,
              semanticLabel: '${product.brand} ${product.name}',
              errorBuilder: (_, _, _) =>
                  const Icon(LucideIcons.shoppingBag, color: AppColors.muted),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.brand,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.desc,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.35,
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

/// Giải thích nguồn gốc sản phẩm gợi ý (minh bạch: không phải quảng cáo trả tiền).
class ProductNote extends StatelessWidget {
  const ProductNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.productsNote(productImageCredit),
      style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
    );
  }
}
