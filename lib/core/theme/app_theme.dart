import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

// LK67 design tokens follow DESIGN.md: near-black canvas, one electric-blue
// CTA gradient, Inter across every tier, and binary 8px / 6px radii.

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double base = 12;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 40;
  static const double section = 48;
  static const double xxxl = 48;
  static const double huge = 80;
  static const double gutter = 16;
  static const double gutterWide = 48;
  static const double bottomClearance = 48;
}

class AppRadii {
  AppRadii._();

  // DESIGN.md keeps two radii: 8px for cards and CTAs, 6px for controls.
  static const double control = 6;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 8;
  static const double lg = 8;
}

class AppSizes {
  AppSizes._();

  static const double minTouchTarget = 44;
  static const double primaryControlHeight = 44;
  static const double maxContentWidth = 1280;
  static const double navMaxWidth = 560;
  static const double topBarHeight = 64;
}

class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 260);
  static const Duration page = Duration(milliseconds: 220);
}

class AppColors {
  AppColors._();

  // Brand voltage, carried only by the primary CTA gradient.
  static const Color primary = Color(0xFF095AE6);
  static const Color primaryDark = Color(0xFF062794);
  static const Color primaryDeepest = Color(0xFF021843);

  // Surfaces.
  static const Color canvas = Color(0xFF0F1014);
  static const Color surfaceElevated = Color(0xFF0D1628);
  static const Color surfaceRaised = Color(0xFF16213A);
  static const Color highlight = Color(0xFFD1E8FF);

  // Graded ink ramp. Subtle ink is lifted from DESIGN.md #707A94 to #757F9A
  // so 14px legal text clears 4.5:1 on both canvas and elevated surfaces.
  static const Color ink = Color(0xFFE5E7EB);
  static const Color inkMuted = Color(0xFF8F98B2);
  static const Color inkTertiary = Color(0xFF757F9A);
  static const Color inkDisabled = Color(0xFF757F9A);

  static const Color hairline = Color(0xFFE5E7EB);
  static const Color hairlineMid = Color(0x66E5E7EB);
  static const Color hairlineSoft = Color(0x24E5E7EB);

  // Status colors reserved for in-product feedback only.
  static const Color toastInfo = Color(0xFF3498DB);
  static const Color toastSuccess = Color(0xFF07BC0C);
  static const Color toastWarning = Color(0xFFF1C40F);
  static const Color toastError = Color(0xFFE74C3C);
  static const Color toastPurple = Color(0xFFBB86FC);

  // Aliases used across the app.
  static const Color background = canvas;
  static const Color backgroundSoft = canvas;
  static const Color surface = surfaceElevated;
  static const Color textPrimary = ink;
  static const Color textSecondary = ink;
  static const Color textMuted = inkMuted;
  static const Color textSubtle = inkTertiary;
  static const Color textDisabled = inkDisabled;
  static const Color accent = highlight;
  static const Color accentDeep = primaryDark;
  static const Color outline = hairlineMid;
  static const Color error = toastError;

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, primaryDark, primaryDeepest],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient ctaGradientHover = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryDark, primaryDeepest],
  );

  // Scrims over photography only. No decorative gradients.
  static const LinearGradient heroScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xCC0F1014),
      Color(0x330F1014),
      Color(0x000F1014),
      Color(0xE60F1014),
      Color(0xFF0F1014),
    ],
    stops: [0.0, 0.22, 0.46, 0.82, 1.0],
  );

  static const LinearGradient detailScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x990F1014),
      Color(0x000F1014),
      Color(0xCC0F1014),
      Color(0xFF0F1014),
    ],
    stops: [0.0, 0.34, 0.82, 1.0],
  );

  static const LinearGradient landscapeScrim = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xF20F1014),
      Color(0x990F1014),
      Color(0x000F1014),
    ],
    stops: [0.0, 0.42, 0.78],
  );
}

/// Inter carries every tier, following the DESIGN.md type ladder.
class AppType {
  AppType._();

  static TextStyle get display => GoogleFonts.inter(
    fontSize: 42,
    fontWeight: FontWeight.w600,
    height: 54 / 42,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static TextStyle get h1 => GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 42 / 32,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static TextStyle get h2 => GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 42 / 32,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static TextStyle get h3 => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 32 / 20,
    color: AppColors.textPrimary,
  );

  static TextStyle get quote => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 28 / 18,
    color: AppColors.textMuted,
  );

  static TextStyle get index => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.1,
    color: AppColors.textMuted,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get body => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 28 / 18,
    color: AppColors.textSecondary,
  );

  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    color: AppColors.textMuted,
  );

  static TextStyle get label => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    color: AppColors.textPrimary,
  );

  static TextStyle get meta => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    color: AppColors.textMuted,
  );

  static TextStyle get eyebrow => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    color: AppColors.textMuted,
  );

  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    color: AppColors.textPrimary,
  );
}

class AppTheme {
  AppTheme._();

  static TextTheme _buildTextTheme(TextTheme base) {
    final inter = GoogleFonts.interTextTheme(base);
    return inter.copyWith(
      displayLarge: inter.displayLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      displayMedium: inter.displayMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      displaySmall: inter.displaySmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      headlineLarge: inter.headlineLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      headlineMedium: inter.headlineMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      headlineSmall: inter.headlineSmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: inter.titleLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: inter.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      titleSmall: inter.titleSmall?.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: inter.bodyLarge?.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w400,
        height: 28 / 18,
      ),
      bodyMedium: inter.bodyMedium?.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w500,
        height: 24 / 16,
      ),
      bodySmall: inter.bodySmall?.copyWith(
        color: AppColors.textSubtle,
        fontWeight: FontWeight.w500,
        height: 20 / 14,
      ),
      labelLarge: inter.labelLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: inter.labelMedium?.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: inter.labelSmall?.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  static ThemeData get darkTheme {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.ink,
      secondary: AppColors.highlight,
      onSecondary: AppColors.canvas,
      surface: AppColors.surfaceElevated,
      onSurface: AppColors.ink,
      surfaceContainerHighest: AppColors.surfaceRaised,
      error: AppColors.toastError,
      onError: AppColors.ink,
      outline: AppColors.inkMuted,
      outlineVariant: AppColors.hairlineSoft,
    );

    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
    );
    const controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadii.control)),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      canvasColor: AppColors.canvas,
      splashColor: AppColors.ink.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      hoverColor: AppColors.ink.withValues(alpha: 0.05),
      focusColor: AppColors.highlight.withValues(alpha: 0.22),
      dividerColor: AppColors.hairlineSoft,
      dividerTheme: const DividerThemeData(
        color: AppColors.hairlineSoft,
        thickness: 1,
        space: 0,
      ),
      iconTheme: const IconThemeData(color: AppColors.ink, size: 22),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: IconThemeData(color: AppColors.ink, size: 22),
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surfaceElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceElevated,
        selectedColor: AppColors.ink,
        checkmarkColor: AppColors.canvas,
        labelStyle: const TextStyle(
          color: AppColors.ink,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.canvas,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: AppColors.hairlineMid, width: 1),
        shape: controlShape,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.canvas,
        hintStyle: const TextStyle(
          color: AppColors.inkMuted,
          fontWeight: FontWeight.w400,
          fontSize: 16,
        ),
        prefixIconColor: AppColors.inkMuted,
        suffixIconColor: AppColors.inkMuted,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.control)),
          borderSide: BorderSide(color: AppColors.hairlineMid, width: 1),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.control)),
          borderSide: BorderSide(color: AppColors.hairlineMid, width: 1),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.control)),
          borderSide: BorderSide(color: AppColors.highlight, width: 1.6),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.control)),
          borderSide: BorderSide(color: AppColors.toastError, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.ink,
          disabledBackgroundColor: AppColors.surfaceRaised,
          disabledForegroundColor: AppColors.inkDisabled,
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.primaryControlHeight,
          ),
          shape: buttonShape,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.primaryControlHeight,
          ),
          side: const BorderSide(color: AppColors.hairlineMid, width: 1),
          shape: buttonShape,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.highlight,
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.minTouchTarget,
          ),
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.minTouchTarget,
          ),
          shape: buttonShape,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          color: AppColors.ink,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: AppColors.highlight,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
          side: BorderSide(color: AppColors.hairlineSoft, width: 1),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        elevation: 0,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceElevated,
        modalBackgroundColor: AppColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.inkMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.md),
          ),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
          side: BorderSide(color: AppColors.hairlineSoft, width: 1),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        circularTrackColor: AppColors.hairlineSoft,
        linearTrackColor: AppColors.hairlineSoft,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadii.control),
          border: Border.all(color: AppColors.hairlineSoft, width: 1),
        ),
        textStyle: const TextStyle(color: AppColors.ink, fontSize: 12),
        waitDuration: const Duration(milliseconds: 400),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.control)),
          side: BorderSide(color: AppColors.hairlineSoft, width: 1),
        ),
        textStyle: TextStyle(color: AppColors.ink, fontSize: 14),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _FadeThroughTransitionsBuilder(),
          TargetPlatform.iOS: _FadeThroughTransitionsBuilder(),
          TargetPlatform.macOS: _FadeThroughTransitionsBuilder(),
          TargetPlatform.linux: _FadeThroughTransitionsBuilder(),
          TargetPlatform.windows: _FadeThroughTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData withFont(ThemeData base) {
    return base.copyWith(
      textTheme: _buildTextTheme(base.textTheme),
      primaryTextTheme: _buildTextTheme(base.primaryTextTheme),
    );
  }

  static ThemeData get theme => withFont(darkTheme);
}

/// 220ms fade with a small rise. Enough to signal a new page, never a show.
class _FadeThroughTransitionsBuilder extends PageTransitionsBuilder {
  const _FadeThroughTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      return child;
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.015),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
