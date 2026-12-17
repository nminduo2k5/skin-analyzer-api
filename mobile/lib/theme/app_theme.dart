import 'package:flutter/material.dart';

/// Bảng màu hướng "Nhật ký da" (design/DESIGN_PROGRESS.md, D03-A).
///
/// Mọi màu chữ dưới đây đạt tương phản WCAG AA (≥ 4,5:1) trên nền trắng và
/// nền [background]. [faint] chỉ dùng cho biểu tượng, đường kẻ (≥ 3:1).
class AppColors {
  AppColors._();

  /// Hồng gỗ: nút chính, mục đang chọn, điểm nhấn.
  static const primary = Color(0xFFA8475F);
  static const primaryDark = Color(0xFF8C3A50);

  /// Nền hồng phấn rất nhạt của toàn app.
  static const background = Color(0xFFF8F3F1);
  static const surface = Colors.white;

  /// Nền nhạt của các khối nhấn (chip, biểu tượng, mục đang chọn).
  static const tint = Color(0xFFF6E6E8);

  /// Chữ chính: nâu mận.
  static const text = Color(0xFF33242A);
  static const muted = Color(0xFF76626B);
  static const faint = Color(0xFF9C8890);
  static const line = Color(0xFFEFE4E2);

  /// Xanh xô thơm: kết quả tốt, cải thiện.
  static const success = Color(0xFF4F7560);
  static const danger = Color(0xFFB3402F);
  static const warning = Color(0xFF9A6214);
  static const warningTint = Color(0xFFF8EEDC);
}

/// Hai họ chữ đóng gói sẵn (assets/fonts, giấy phép OFL), đủ dấu tiếng Việt.
class AppFonts {
  AppFonts._();

  /// Chữ có chân, dùng cho lời chào, tiêu đề lớn và con số điểm.
  static const display = 'Lora';
  static const body = 'BeVietnamPro';
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.surface,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.success,
          error: AppColors.danger,
          onSurface: AppColors.text,
          onSurfaceVariant: AppColors.muted,
          outline: AppColors.line,
          outlineVariant: AppColors.line,
          primaryContainer: AppColors.tint,
          onPrimaryContainer: AppColors.primaryDark,
          secondaryContainer: AppColors.tint,
          onSecondaryContainer: AppColors.primaryDark,
          surfaceContainerHighest: AppColors.background,
        );

    final base = ThemeData(useMaterial3: true, fontFamily: AppFonts.body);
    final text = base.textTheme
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text)
        .copyWith(
          headlineMedium: const TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
            height: 1.2,
          ),
          titleLarge: const TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        );
    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(99),
    );
    const buttonText = TextStyle(
      fontFamily: AppFonts.body,
      fontWeight: FontWeight.w600,
      fontSize: 15,
    );

    return base.copyWith(
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.display,
          color: AppColors.text,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.line,
          disabledForegroundColor: AppColors.muted,
          minimumSize: const Size.fromHeight(52),
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: AppColors.surface,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.line),
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(
            fontFamily: AppFonts.body,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.tint,
          selectedForegroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.muted,
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        labelStyle: const TextStyle(color: AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.tint,
        height: 68,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.muted,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
    );
  }
}
