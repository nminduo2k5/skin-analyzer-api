import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../l10n/l10n.dart';
import '../screens/account_screen.dart';
import '../screens/analyze_screen.dart';
import '../screens/history_screen.dart';
import '../screens/home_screen.dart';
import '../screens/products_screen.dart';
import '../theme/app_theme.dart';

/// Chỉ số các tab ở thanh điều hướng dưới.
class AppTab {
  AppTab._();

  static const home = 0;
  static const analyze = 1;
  static const history = 2;
  static const products = 3;
  static const account = 4;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = AppTab.home;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Nút Back của Android đưa về Trang chủ trước khi thoát ứng dụng.
      canPop: _index == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(AppTab.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenTab: _goTo),
            const AnalyzeScreen(),
            const HistoryScreen(),
            const ProductsScreen(),
            const AccountScreen(),
          ],
        ),
        bottomNavigationBar: _BottomBar(current: _index, onSelect: _goTo),
      ),
    );
  }
}

/// Thanh điều hướng dưới: 2 mục mỗi bên, nút "Soi da" tròn nổi ở giữa.
class _BottomBar extends StatelessWidget {
  final int current;
  final ValueChanged<int> onSelect;

  const _BottomBar({required this.current, required this.onSelect});

  static const double _barHeight = 64;
  static const double _scanSize = 52;
  static const double _scanLift = 26;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final l10n = context.l10n;
    Widget item(int tab, IconData icon, String label) => Expanded(
      child: _NavItem(
        icon: icon,
        label: label,
        selected: current == tab,
        onTap: () => onSelect(tab),
      ),
    );

    return SizedBox(
      height: _barHeight + bottom + _scanLift,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: _scanLift,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: bottom),
                child: Row(
                  children: [
                    item(AppTab.home, LucideIcons.home, l10n.shellHome),
                    item(
                      AppTab.history,
                      LucideIcons.barChart3,
                      l10n.shellHistory,
                    ),
                    Expanded(
                      child: _ScanLabel(
                        selected: current == AppTab.analyze,
                        onTap: () => onSelect(AppTab.analyze),
                      ),
                    ),
                    item(
                      AppTab.products,
                      LucideIcons.shoppingBag,
                      l10n.shellProducts,
                    ),
                    item(AppTab.account, LucideIcons.user, l10n.shellAccount),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: _ScanButton(
                size: _scanSize,
                selected: current == AppTab.analyze,
                onTap: () => onSelect(AppTab.analyze),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 28,
              decoration: BoxDecoration(
                color: selected ? AppColors.tint : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 21, color: color),
            ),
            const SizedBox(height: 4),
            _Label(label, color: color, selected: selected),
          ],
        ),
      ),
    );
  }
}

/// Nhãn dưới nút Soi da, thẳng hàng với nhãn các mục khác.
class _ScanLabel extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const _ScanLabel({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _Label(
              context.l10n.shellScan,
              color: selected ? AppColors.primary : AppColors.text,
              selected: true,
            ),
            const SizedBox(height: 9),
          ],
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  final double size;
  final bool selected;
  final VoidCallback onTap;

  const _ScanButton({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.shellScan,
      excludeSemantics: true,
      child: Container(
        // Viền màu nền tách nút khỏi thanh điều hướng.
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
        ),
        child: Material(
          color: selected ? AppColors.primaryDark : AppColors.primary,
          shape: const CircleBorder(),
          elevation: 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: const Icon(
                LucideIcons.scanFace,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final Color color;
  final bool selected;

  const _Label(this.text, {required this.color, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: TextStyle(
        fontSize: 12,
        height: 1.2,
        color: color,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}
