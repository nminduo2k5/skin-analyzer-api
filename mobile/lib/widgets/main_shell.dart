import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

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
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                blurRadius: 20,
                color: Color(0x11000000),
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _index,
            onTap: _goTo,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.muted,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.home),
                label: 'Trang chủ',
              ),
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.scanFace),
                label: 'Phân tích',
              ),
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.barChart3),
                label: 'Lịch sử',
              ),
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.shoppingBag),
                label: 'Sản phẩm',
              ),
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.user),
                label: 'Tài khoản',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
