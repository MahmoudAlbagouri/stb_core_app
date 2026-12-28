import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../motion/stb_page_transitions.dart';
import 'stb_colors.dart';
import 'stb_tokens.dart';

/// يبني `ThemeData` من ألوان الهوية، فلا يحتاج أي Widget ضبط خط أو حد بنفسه.
///
/// الهوية (Design System «STB ERP»): الخط IBM Plex Sans Arabic بأوزان 400 و500
/// و600 فقط، الكروت بحد 1px بلا ظل، الحقول بحد `lineStrong` (3:1) وتركيز
/// `focusRing`، والعنصر النشط خلفية `brandSoft` ونص `accent`.
abstract final class StbTheme {
  static const fontFamily = 'IBM Plex Sans Arabic';

  /// أرقام المستندات والأكواد (`$font-mono` في الويب). تطبيق لا يضمّن الخط
  /// يرجع لخط الواجهة.
  static const monoFamily = 'IBM Plex Mono';

  /// نمط رقم مستند أو كود فوق أي نص حوله: `style.merge(StbTheme.code)`
  static const code = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: [fontFamily],
  );

  static final ThemeData light = _build(StbColors.light, Brightness.light);
  static final ThemeData dark = _build(StbColors.dark, Brightness.dark);

  static ThemeData _build(StbColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      secondary: c.primary,
      onSecondary: Colors.white,
      error: c.danger,
      onError: c.onAccent,
      surface: c.surface2,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      // ما يأخذه Material وحده: أزرار الأيقونات والحدود
      secondaryContainer: c.brandSoft,
      onSecondaryContainer: c.accent,
      outline: c.lineStrong,
      outlineVariant: c.border,
    );

    final textTheme = _textTheme(c);
    final fieldBorder = OutlineInputBorder(
      borderRadius: StbRadius.field,
      borderSide: BorderSide(color: c.lineStrong),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      // الخلفية خلف الصفحات (`StbBackground` من الموجّه)، والصفحات شفافة فوقها
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: c.background,
      extensions: [c],
      dividerColor: c.border,
      splashFactory: InkRipple.splashFactory,
      highlightColor: c.surface3,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: StbPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: StbPageTransitionsBuilder(),
        },
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: c.danger,
        textColor: c.onAccent,
        largeSize: 16,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        textStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          height: 1,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        centerTitle: false,
        foregroundColor: c.textPrimary,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface2,
        hintStyle: textTheme.bodyMedium?.copyWith(color: c.textMuted),
        errorStyle: textTheme.bodySmall?.copyWith(color: c.danger),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: StbSpace.s3,
          vertical: StbSpace.s3,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        disabledBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.focusRing, width: 2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.danger),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.danger, width: 2),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface2,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        shape: const RoundedRectangleBorder(borderRadius: StbRadius.sheet),
        showDragHandle: true,
        dragHandleColor: c.borderLight,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface2,
        surfaceTintColor: Colors.transparent,
        barrierColor: c.scrim,
        shape: RoundedRectangleBorder(borderRadius: StbRadius.card),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface2,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: c.surface2,
        headerForegroundColor: c.textPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surface2,
        contentTextStyle: textTheme.bodyMedium,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: StbRadius.field,
          side: BorderSide(color: c.border),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent),
      navigationBarTheme: NavigationBarThemeData(
        // مسطّح ومعتم بخط علوي: لا زجاج فوق خلفية متحركة
        backgroundColor: c.surface2,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.brandSoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? c.accent
                : c.textMuted,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? c.accent
                : c.textMuted,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: StbRadius.field),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStatePropertyAll(BorderSide(color: c.lineStrong)),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? c.accent
                : c.textSecondary,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? c.brandSoft
                : c.surface2,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: StbRadius.field),
          ),
        ),
      ),
      // تبويبات نصية بخط سفلي 2px للنشط (doc-tab في الويب)
      tabBarTheme: TabBarThemeData(
        dividerColor: c.border,
        indicatorColor: c.primary,
        labelColor: c.textPrimary,
        unselectedLabelColor: c.textMuted,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.onAccent : c.lineStrong,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.accent : c.surface,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.accent : c.lineStrong,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: c.surface3,
          disabledForegroundColor: c.textMuted,
          minimumSize: const Size(0, 40),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: StbRadius.field),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          backgroundColor: c.surface2,
          side: BorderSide(color: c.lineStrong),
          minimumSize: const Size(0, 40),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: StbRadius.field),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accent,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: StbRadius.field),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface2,
        selectedColor: c.brandSoft,
        disabledColor: c.surface,
        checkmarkColor: c.accent,
        side: BorderSide(color: c.lineStrong),
        labelStyle: textTheme.labelLarge?.copyWith(color: c.textSecondary),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(color: c.accent),
        shape: RoundedRectangleBorder(borderRadius: StbRadius.field),
        showCheckmark: false,
      ),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: c.lineStrong, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StbRadius.sm),
        ),
      ),
    );
  }

  /// السلم: الأوزان 400 للنص، 500 للعناوين الصغيرة والأزرار، 600 للعناوين.
  /// لا 700 ولا 800 (الخط مضمّن بثلاثة أوزان فقط).
  static TextTheme _textTheme(StbColors c) {
    TextStyle style(double size, FontWeight weight, Color color) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.5,
    );

    return TextTheme(
      displaySmall: style(StbFontSize.xxxl, FontWeight.w600, c.textPrimary),
      headlineMedium: style(StbFontSize.xxl, FontWeight.w600, c.textPrimary),
      titleLarge: style(StbFontSize.xl, FontWeight.w600, c.textPrimary),
      titleMedium: style(StbFontSize.lg, FontWeight.w600, c.textPrimary),
      titleSmall: style(StbFontSize.base, FontWeight.w600, c.textPrimary),
      bodyLarge: style(StbFontSize.base, FontWeight.w400, c.textPrimary),
      bodyMedium: style(StbFontSize.sm, FontWeight.w400, c.textPrimary),
      bodySmall: style(StbFontSize.xs, FontWeight.w400, c.textSecondary),
      labelLarge: style(StbFontSize.sm, FontWeight.w500, c.textPrimary),
      labelMedium: style(StbFontSize.xs, FontWeight.w500, c.textSecondary),
      labelSmall: style(11, FontWeight.w500, c.textMuted),
    );
  }
}
