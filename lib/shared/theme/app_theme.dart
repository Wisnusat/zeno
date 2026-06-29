import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

/// App-wide [ThemeData] for Zeno.
///
/// Translates the Stripi-inspired design system into Flutter's theme API.
/// Every UI layer must use tokens from this theme — no hard-coded styles.
///
/// Usage in main.dart:
/// ```dart
/// MaterialApp(theme: AppTheme.light, ...)
/// ```
abstract final class AppTheme {
  static ThemeData get light => _build();

  static ThemeData _build() {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      // Primary
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primarySubdued,
      onPrimaryContainer: AppColors.primaryDeep,
      // Secondary — deep navy for featured surfaces
      secondary: AppColors.brandDark900,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: AppColors.canvasSoft,
      onSecondaryContainer: AppColors.ink,
      // Tertiary — cream warm accent
      tertiary: AppColors.lemon,
      onTertiary: AppColors.ink,
      tertiaryContainer: AppColors.canvasCream,
      onTertiaryContainer: AppColors.ink,
      // Semantic
      error: AppColors.error,
      onError: AppColors.onPrimary,
      errorContainer: AppColors.balanceCriticalBg,
      onErrorContainer: AppColors.balanceNegativeText,
      // Surfaces
      surface: AppColors.canvas,
      onSurface: AppColors.ink,
      surfaceContainerHighest: AppColors.canvasSoft,
      onSurfaceVariant: AppColors.inkSecondary,
      // Outline
      outline: AppColors.hairline,
      outlineVariant: AppColors.hairlineInput,
      // Inverse
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.onPrimary,
      inversePrimary: AppColors.primarySoft,
      // Shadow
      shadow: const Color(0x14003770),
      scrim: const Color(0x80000000),
    );

    // Base text theme from bundled Inter (applied globally)
    final textTheme = TextTheme(
      displayLarge: AppTextStyles.displayXxl,
      displayMedium: AppTextStyles.displayXl,
      displaySmall: AppTextStyles.displayLg,
      headlineLarge: AppTextStyles.displayMd,
      headlineMedium: AppTextStyles.headingLg,
      headlineSmall: AppTextStyles.headingMd,
      titleLarge: AppTextStyles.headingSm,
      titleMedium: AppTextStyles.bodyLg,
      titleSmall: AppTextStyles.bodyMd,
      bodyLarge: AppTextStyles.bodyLg,
      bodyMedium: AppTextStyles.bodyMd,
      bodySmall: AppTextStyles.bodyTabular,
      labelLarge: AppTextStyles.buttonMd,
      labelMedium: AppTextStyles.buttonSm,
      labelSmall: AppTextStyles.caption,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: colorScheme,
      textTheme: textTheme,

      // -----------------------------------------------------------------------
      // Scaffold & background
      // -----------------------------------------------------------------------
      scaffoldBackgroundColor: AppColors.canvas,

      // -----------------------------------------------------------------------
      // AppBar
      // -----------------------------------------------------------------------
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x14003770),
        centerTitle: false,
        titleTextStyle: AppTextStyles.headingMd,
        toolbarHeight: 56,
      ),

      // -----------------------------------------------------------------------
      // Card
      // -----------------------------------------------------------------------
      cardTheme: CardThemeData(
        color: AppColors.canvas,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.hairline, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // -----------------------------------------------------------------------
      // Elevated button — full-width primary pill
      // -----------------------------------------------------------------------
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.primarySubdued,
          disabledForegroundColor: AppColors.primaryDeep,
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: AppTextStyles.buttonMd,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, // 16px
            vertical: AppSpacing.sm,  // 8px
          ),
          minimumSize: const Size(double.infinity, 48),
          shape: const StadiumBorder(), // pill shape
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return AppColors.primaryPress;
            }
            if (states.contains(WidgetState.disabled)) {
              return AppColors.primarySubdued;
            }
            return AppColors.primary;
          }),
        ),
      ),

      // -----------------------------------------------------------------------
      // Outlined button — secondary pill
      // -----------------------------------------------------------------------
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.buttonMd,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          minimumSize: const Size(double.infinity, 48),
          side: const BorderSide(color: AppColors.primary),
          shape: const StadiumBorder(),
        ),
      ),

      // -----------------------------------------------------------------------
      // Text button — inline link style
      // -----------------------------------------------------------------------
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.primary),
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),

      // -----------------------------------------------------------------------
      // Icon button
      // -----------------------------------------------------------------------
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(44, 44), // WCAG touch target
        ),
      ),

      // -----------------------------------------------------------------------
      // FAB — primary pill
      // -----------------------------------------------------------------------
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: StadiumBorder(),
      ),

      // -----------------------------------------------------------------------
      // Input decoration
      // -----------------------------------------------------------------------
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.canvas,
        hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
        labelStyle: AppTextStyles.bodyMd,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, // 12px
          vertical: AppSpacing.sm,  // 8px
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm), // 6px
          borderSide: const BorderSide(color: AppColors.hairlineInput),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.hairlineInput),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),

      // -----------------------------------------------------------------------
      // Bottom navigation bar
      // -----------------------------------------------------------------------
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.canvas,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.inkMute,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),

      // -----------------------------------------------------------------------
      // Bottom sheet (used for RecordTransactionSheet etc.)
      // -----------------------------------------------------------------------
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        modalElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl), // 16px
          ),
        ),
        showDragHandle: true,
        dragHandleColor: AppColors.hairline,
      ),

      // -----------------------------------------------------------------------
      // Chip (category chips)
      // -----------------------------------------------------------------------
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.canvasSoft,
        selectedColor: AppColors.primarySubdued,
        labelStyle: AppTextStyles.buttonSm.copyWith(color: AppColors.inkSecondary),
        side: const BorderSide(color: AppColors.hairline),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        shape: const StadiumBorder(),
      ),

      // -----------------------------------------------------------------------
      // Divider
      // -----------------------------------------------------------------------
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),

      // -----------------------------------------------------------------------
      // Dialog
      // -----------------------------------------------------------------------
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: AppTextStyles.headingMd,
        contentTextStyle: AppTextStyles.bodyMd,
      ),

      // -----------------------------------------------------------------------
      // Snackbar (used for "Saved offline" etc.)
      // -----------------------------------------------------------------------
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.brandDark900,
        contentTextStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.onPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      // -----------------------------------------------------------------------
      // Progress indicator
      // -----------------------------------------------------------------------
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primarySubdued,
        circularTrackColor: AppColors.canvasSoft,
      ),

      // -----------------------------------------------------------------------
      // Date picker — branded indigo header, rounded canvas surface
      // -----------------------------------------------------------------------
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        headerBackgroundColor: AppColors.primary,
        headerForegroundColor: AppColors.onPrimary,
        headerHeadlineStyle: AppTextStyles.headingLg.copyWith(
          color: AppColors.onPrimary,
        ),
        headerHelpStyle: AppTextStyles.caption.copyWith(
          color: AppColors.onPrimary,
        ),
        weekdayStyle: AppTextStyles.caption.copyWith(color: AppColors.inkMute),
        dayStyle: AppTextStyles.bodyMd,
        dayShape: const WidgetStatePropertyAll(CircleBorder()),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.onPrimary;
          if (states.contains(WidgetState.disabled)) {
            return AppColors.inkMute.withValues(alpha: 0.4);
          }
          return AppColors.ink;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppColors.primary : null),
        // When today is also the selected day, keep the text white (not indigo
        // on indigo). Only un-selected today shows the indigo accent.
        todayForegroundColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.onPrimary
                : AppColors.primary),
        todayBorder: const BorderSide(color: AppColors.primary),
        yearStyle: AppTextStyles.bodyMd,
        yearForegroundColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.onPrimary
                : AppColors.ink),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppColors.primary : null),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.buttonSm,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          minimumSize: const Size(72, 44),
        ),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.inkMute,
          textStyle: AppTextStyles.buttonSm,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          minimumSize: const Size(72, 44),
        ),
      ),
    );
  }
}
