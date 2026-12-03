import 'package:flutter/material.dart';

/// Primitive colors behind the semantic Astryx theme roles.
///
/// Widgets consume [ColorScheme] or [AstryxTokens], never these values directly.
class AppPalette {
  const AppPalette._();

  // Dark roles pinned by the Nous PRD, completed with Astryx semantic stops.
  static const darkBody = Color(0xFF0D0D0F);
  static const darkSurface = Color(0xFF16161A);
  static const darkInteractive = Color(0xFF1E1E24);
  static const darkBorder = Color(0xFF2A2A32);
  static const darkBorderEmphasized = Color(0xFF494D53);
  static const darkTextPrimary = Color(0xFFF4F4F5);
  static const darkTextSecondary = Color(0xFFB0B5BB);
  static const darkTextDisabled = Color(0xFF6F747C);
  static const darkCodeSurface = Color(0xFF111112);

  // Astryx neutral light roles.
  static const lightBody = Color(0xFFF1F4F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightInteractive = Color(0xFFE7EDF2);
  static const lightBorder = Color(0xFFD8E0E7);
  static const lightBorderEmphasized = Color(0xFFCCD3DB);
  static const lightTextPrimary = Color(0xFF0A1317);
  static const lightTextSecondary = Color(0xFF445564);
  static const lightTextDisabled = Color(0xFFA4B0BC);
  static const lightCodeSurface = Color(0xFFE7EDF2);

  // Shared action and status ramps.
  static const accent = Color(0xFF0171E3);
  static const accentPressed = Color(0xFF0064E0);
  static const accentMutedDark = Color(0x3F0082FB);
  static const accentMutedLight = Color(0x330082FB);
  static const textAccentDark = Color(0xFFAFD7FF);
  static const textAccentLight = Color(0xFF042F97);

  static const info = Color(0xFF0064E0);
  static const infoMutedDark = Color(0x3F0082FB);
  static const infoMutedLight = Color(0x330082FB);
  static const success = Color(0xFF0D8626);
  static const successMutedDark = Color(0x3F0B991F);
  static const successMutedLight = Color(0x330B991F);
  static const warning = Color(0xFFF2C00B);
  static const warningMutedDark = Color(0x3FE2A400);
  static const warningMutedLight = Color(0x33E2A400);
  static const error = Color(0xFFF5394F);
  static const errorMutedDark = Color(0x3FF5394F);
  static const errorMutedLight = Color(0x33E3193B);

  static const textInfoDark = Color(0xFFAFD7FF);
  static const textInfoLight = Color(0xFF042F97);
  static const textSuccessDark = Color(0xFFA5F690);
  static const textSuccessLight = Color(0xFF09441F);
  static const textWarningDark = Color(0xFFFBCE03);
  static const textWarningLight = Color(0xFF753F07);
  static const textErrorDark = Color(0xFFFFB2B8);
  static const textErrorLight = Color(0xFF7B0210);
}
