import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Semantic Astryx roles ported to Flutter for Nous.
class AstryxTokens extends ThemeExtension<AstryxTokens> {
  const AstryxTokens({
    required this.body,
    required this.surface,
    required this.interactive,
    required this.border,
    required this.borderEmphasized,
    required this.accent,
    required this.accentMuted,
    required this.accentPressed,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.textAccent,
    required this.info,
    required this.infoMuted,
    required this.textInfo,
    required this.success,
    required this.successMuted,
    required this.textSuccess,
    required this.warning,
    required this.warningMuted,
    required this.textWarning,
    required this.error,
    required this.errorMuted,
    required this.textError,
    required this.codeSurface,
    required this.shadowLow,
  });

  final Color body;
  final Color surface;
  final Color interactive;
  final Color border;
  final Color borderEmphasized;
  final Color accent;
  final Color accentMuted;
  final Color accentPressed;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color textAccent;
  final Color info;
  final Color infoMuted;
  final Color textInfo;
  final Color success;
  final Color successMuted;
  final Color textSuccess;
  final Color warning;
  final Color warningMuted;
  final Color textWarning;
  final Color error;
  final Color errorMuted;
  final Color textError;
  final Color codeSurface;
  final List<BoxShadow> shadowLow;

  static const double spaceHalf = 2;
  static const double space1 = 4;
  static const double space1Half = 6;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;
  static const double space10 = 40;
  static const double space12 = 48;

  static const double radiusInner = 4;
  static const double radiusElement = 8;
  static const double radiusContainer = 12;
  static const double radiusPage = 28;
  static const double radiusFull = 9999;

  static const double minimumTapTarget = 48;
  static const Duration durationFast = Duration(milliseconds: 175);
  static const Duration durationMedium = Duration(milliseconds: 410);

  static AstryxTokens dark() => const AstryxTokens(
    body: AppPalette.darkBody,
    surface: AppPalette.darkSurface,
    interactive: AppPalette.darkInteractive,
    border: AppPalette.darkBorder,
    borderEmphasized: AppPalette.darkBorderEmphasized,
    accent: AppPalette.accent,
    accentMuted: AppPalette.accentMutedDark,
    accentPressed: AppPalette.accentPressed,
    onAccent: Colors.white,
    textPrimary: AppPalette.darkTextPrimary,
    textSecondary: AppPalette.darkTextSecondary,
    textDisabled: AppPalette.darkTextDisabled,
    textAccent: AppPalette.textAccentDark,
    info: AppPalette.info,
    infoMuted: AppPalette.infoMutedDark,
    textInfo: AppPalette.textInfoDark,
    success: AppPalette.success,
    successMuted: AppPalette.successMutedDark,
    textSuccess: AppPalette.textSuccessDark,
    warning: AppPalette.warning,
    warningMuted: AppPalette.warningMutedDark,
    textWarning: AppPalette.textWarningDark,
    error: AppPalette.error,
    errorMuted: AppPalette.errorMutedDark,
    textError: AppPalette.textErrorDark,
    codeSurface: AppPalette.darkCodeSurface,
    shadowLow: [
      BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x33000000), blurRadius: 1, offset: Offset(0, 1)),
    ],
  );

  static AstryxTokens light() => const AstryxTokens(
    body: AppPalette.lightBody,
    surface: AppPalette.lightSurface,
    interactive: AppPalette.lightInteractive,
    border: AppPalette.lightBorder,
    borderEmphasized: AppPalette.lightBorderEmphasized,
    accent: AppPalette.accent,
    accentMuted: AppPalette.accentMutedLight,
    accentPressed: AppPalette.accentPressed,
    onAccent: Colors.white,
    textPrimary: AppPalette.lightTextPrimary,
    textSecondary: AppPalette.lightTextSecondary,
    textDisabled: AppPalette.lightTextDisabled,
    textAccent: AppPalette.textAccentLight,
    info: AppPalette.info,
    infoMuted: AppPalette.infoMutedLight,
    textInfo: AppPalette.textInfoLight,
    success: AppPalette.success,
    successMuted: AppPalette.successMutedLight,
    textSuccess: AppPalette.textSuccessLight,
    warning: AppPalette.warning,
    warningMuted: AppPalette.warningMutedLight,
    textWarning: AppPalette.textWarningLight,
    error: AppPalette.error,
    errorMuted: AppPalette.errorMutedLight,
    textError: AppPalette.textErrorLight,
    codeSurface: AppPalette.lightCodeSurface,
    shadowLow: [
      BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x1A000000), blurRadius: 1, offset: Offset(0, 1)),
    ],
  );

  @override
  AstryxTokens copyWith({
    Color? body,
    Color? surface,
    Color? interactive,
    Color? border,
    Color? borderEmphasized,
    Color? accent,
    Color? accentMuted,
    Color? accentPressed,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? textAccent,
    Color? info,
    Color? infoMuted,
    Color? textInfo,
    Color? success,
    Color? successMuted,
    Color? textSuccess,
    Color? warning,
    Color? warningMuted,
    Color? textWarning,
    Color? error,
    Color? errorMuted,
    Color? textError,
    Color? codeSurface,
    List<BoxShadow>? shadowLow,
  }) {
    return AstryxTokens(
      body: body ?? this.body,
      surface: surface ?? this.surface,
      interactive: interactive ?? this.interactive,
      border: border ?? this.border,
      borderEmphasized: borderEmphasized ?? this.borderEmphasized,
      accent: accent ?? this.accent,
      accentMuted: accentMuted ?? this.accentMuted,
      accentPressed: accentPressed ?? this.accentPressed,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      textAccent: textAccent ?? this.textAccent,
      info: info ?? this.info,
      infoMuted: infoMuted ?? this.infoMuted,
      textInfo: textInfo ?? this.textInfo,
      success: success ?? this.success,
      successMuted: successMuted ?? this.successMuted,
      textSuccess: textSuccess ?? this.textSuccess,
      warning: warning ?? this.warning,
      warningMuted: warningMuted ?? this.warningMuted,
      textWarning: textWarning ?? this.textWarning,
      error: error ?? this.error,
      errorMuted: errorMuted ?? this.errorMuted,
      textError: textError ?? this.textError,
      codeSurface: codeSurface ?? this.codeSurface,
      shadowLow: shadowLow ?? this.shadowLow,
    );
  }

  @override
  AstryxTokens lerp(ThemeExtension<AstryxTokens>? other, double t) {
    if (other is! AstryxTokens) return this;
    return AstryxTokens(
      body: Color.lerp(body, other.body, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      interactive: Color.lerp(interactive, other.interactive, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderEmphasized: Color.lerp(
        borderEmphasized,
        other.borderEmphasized,
        t,
      )!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentMuted: Color.lerp(accentMuted, other.accentMuted, t)!,
      accentPressed: Color.lerp(accentPressed, other.accentPressed, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textAccent: Color.lerp(textAccent, other.textAccent, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoMuted: Color.lerp(infoMuted, other.infoMuted, t)!,
      textInfo: Color.lerp(textInfo, other.textInfo, t)!,
      success: Color.lerp(success, other.success, t)!,
      successMuted: Color.lerp(successMuted, other.successMuted, t)!,
      textSuccess: Color.lerp(textSuccess, other.textSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningMuted: Color.lerp(warningMuted, other.warningMuted, t)!,
      textWarning: Color.lerp(textWarning, other.textWarning, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorMuted: Color.lerp(errorMuted, other.errorMuted, t)!,
      textError: Color.lerp(textError, other.textError, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      shadowLow: t < 0.5 ? shadowLow : other.shadowLow,
    );
  }
}

extension AstryxTokensX on BuildContext {
  AstryxTokens get astryx => Theme.of(this).extension<AstryxTokens>()!;
}
