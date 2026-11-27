import 'package:flutter/material.dart';

import 'astryx_tokens.dart';

/// Material 3 theme backed by the Astryx semantic token model.
class AppTheme {
  const AppTheme._();

  static TextStyle mono({
    double fontSize = 13,
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: 1.45,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData dark() => _build(AstryxTokens.dark(), Brightness.dark);

  static ThemeData light() => _build(AstryxTokens.light(), Brightness.light);

  static ThemeData _build(AstryxTokens tokens, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final textTheme = _textTheme(base.textTheme, tokens);
    final scheme =
        (isDark
                ? ColorScheme.dark(
                    primary: tokens.accent,
                    onPrimary: tokens.onAccent,
                    secondary: tokens.accent,
                    onSecondary: tokens.onAccent,
                    error: tokens.error,
                    onError: const Color(0xFF0A1317),
                    surface: tokens.body,
                    onSurface: tokens.textPrimary,
                  )
                : ColorScheme.light(
                    primary: tokens.accent,
                    onPrimary: tokens.onAccent,
                    secondary: tokens.accent,
                    onSecondary: tokens.onAccent,
                    error: tokens.error,
                    onError: Colors.white,
                    surface: tokens.body,
                    onSurface: tokens.textPrimary,
                  ))
            .copyWith(
              primaryContainer: tokens.accentMuted,
              onPrimaryContainer: tokens.textAccent,
              secondaryContainer: tokens.interactive,
              onSecondaryContainer: tokens.textPrimary,
              surfaceDim: tokens.body,
              surfaceBright: tokens.interactive,
              surfaceContainerLowest: tokens.body,
              surfaceContainerLow: tokens.surface,
              surfaceContainer: tokens.surface,
              surfaceContainerHigh: tokens.interactive,
              surfaceContainerHighest: tokens.interactive,
              onSurfaceVariant: tokens.textSecondary,
              outline: tokens.borderEmphasized,
              outlineVariant: tokens.border,
              inverseSurface: tokens.textPrimary,
              onInverseSurface: tokens.body,
              inversePrimary: tokens.textAccent,
              shadow: const Color(0xFF000000),
              scrim: const Color(0xCC000000),
            );

    final elementShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
    );
    final outlinedShape = elementShape.copyWith(
      side: BorderSide(color: tokens.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.body,
      canvasColor: tokens.body,
      dividerColor: tokens.border,
      disabledColor: tokens.textDisabled,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.body,
        foregroundColor: tokens.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        toolbarHeight: 64,
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusContainer),
          side: BorderSide(color: tokens.border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.accentMuted,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? tokens.textAccent
                : tokens.textSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? tokens.textPrimary
                : tokens.textSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.accentMuted,
        useIndicator: true,
        minWidth: 80,
        minExtendedWidth: 224,
        selectedIconTheme: IconThemeData(color: tokens.textAccent, size: 22),
        unselectedIconTheme: IconThemeData(
          color: tokens.textSecondary,
          size: 22,
        ),
        selectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: tokens.textPrimary,
        ),
        unselectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: tokens.textSecondary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.interactive,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        labelStyle: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: tokens.textAccent,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          borderSide: BorderSide(color: tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          borderSide: BorderSide(color: tokens.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          borderSide: BorderSide(color: tokens.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          borderSide: BorderSide(color: tokens.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, AstryxTokens.minimumTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: elementShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AstryxTokens.minimumTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          foregroundColor: tokens.textPrimary,
          shape: outlinedShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, AstryxTokens.minimumTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          foregroundColor: tokens.textAccent,
          shape: elementShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.square(AstryxTokens.minimumTapTarget),
          ),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return tokens.textDisabled;
            }
            return tokens.textSecondary;
          }),
          shape: WidgetStatePropertyAll(elementShape),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: tokens.interactive,
        selectedColor: tokens.accentMuted,
        disabledColor: tokens.interactive,
        side: BorderSide(color: tokens.border),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium?.copyWith(color: tokens.textPrimary),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: tokens.textAccent,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(48, AstryxTokens.minimumTapTarget),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? tokens.accentMuted
                : tokens.interactive;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? tokens.textAccent
                : tokens.textSecondary;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: tokens.border)),
          shape: WidgetStatePropertyAll(elementShape),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      listTileTheme: ListTileThemeData(
        textColor: tokens.textPrimary,
        iconColor: tokens.textSecondary,
        minVerticalPadding: 12,
        minTileHeight: 56,
        shape: elementShape,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.textSecondary,
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.border, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusPage),
        ),
        titleTextStyle: textTheme.headlineMedium,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        modalBackgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AstryxTokens.radiusPage),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.interactive,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.textPrimary,
        ),
        actionTextColor: tokens.textAccent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          side: BorderSide(color: tokens.border),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.interactive,
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          border: Border.all(color: tokens.border),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: tokens.textPrimary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tokens.accent,
        linearTrackColor: tokens.interactive,
        circularTrackColor: tokens.interactive,
      ),
      extensions: [tokens],
    );
  }

  static TextTheme _textTheme(TextTheme base, AstryxTokens tokens) {
    TextStyle style(
      double size,
      double height, {
      FontWeight weight = FontWeight.w400,
      Color? color,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontSize: size,
        height: height,
        fontWeight: weight,
        color: color ?? tokens.textPrimary,
        letterSpacing: letterSpacing,
      );
    }

    return base.copyWith(
      displayLarge: style(
        42,
        48 / 42,
        weight: FontWeight.w600,
        letterSpacing: -1,
      ),
      displayMedium: style(
        35,
        40 / 35,
        weight: FontWeight.w600,
        letterSpacing: -.8,
      ),
      displaySmall: style(
        29,
        36 / 29,
        weight: FontWeight.w600,
        letterSpacing: -.6,
      ),
      headlineLarge: style(
        24,
        32 / 24,
        weight: FontWeight.w600,
        letterSpacing: -.4,
      ),
      headlineMedium: style(
        20,
        28 / 20,
        weight: FontWeight.w600,
        letterSpacing: -.25,
      ),
      headlineSmall: style(
        17,
        24 / 17,
        weight: FontWeight.w600,
        letterSpacing: -.15,
      ),
      titleLarge: style(
        17,
        24 / 17,
        weight: FontWeight.w600,
        letterSpacing: -.15,
      ),
      titleMedium: style(14, 20 / 14, weight: FontWeight.w600),
      titleSmall: style(12, 20 / 12, weight: FontWeight.w600),
      bodyLarge: style(17, 24 / 17),
      bodyMedium: style(14, 20 / 14),
      bodySmall: style(12, 16 / 12, color: tokens.textSecondary),
      labelLarge: style(14, 20 / 14, weight: FontWeight.w600),
      labelMedium: style(12, 16 / 12, weight: FontWeight.w600),
      labelSmall: style(
        10,
        16 / 10,
        weight: FontWeight.w600,
        letterSpacing: .2,
      ),
    );
  }
}
