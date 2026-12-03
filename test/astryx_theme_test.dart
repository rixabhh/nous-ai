import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/app/theme/app_palette.dart';
import 'package:nous/app/theme/app_theme.dart';
import 'package:nous/app/theme/astryx_tokens.dart';
import 'package:nous/shared/widgets/app_button.dart';
import 'package:nous/shared/widgets/app_surface.dart';

void main() {
  test('dark theme exposes the PRD Astryx surface roles', () {
    final theme = AppTheme.dark();
    final tokens = theme.extension<AstryxTokens>()!;

    expect(theme.scaffoldBackgroundColor, AppPalette.darkBody);
    expect(tokens.surface, AppPalette.darkSurface);
    expect(tokens.interactive, AppPalette.darkInteractive);
    expect(tokens.border, AppPalette.darkBorder);
    expect(theme.textTheme.bodyMedium?.fontSize, 14);
    expect(theme.textTheme.headlineMedium?.fontSize, 20);
    expect(theme.colorScheme.primary, AppPalette.accent);
  });

  test('dark text and action pairs meet WCAG AA contrast', () {
    final tokens = AstryxTokens.dark();

    expect(
      _contrast(tokens.textPrimary, tokens.body),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(tokens.textSecondary, tokens.interactive),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(tokens.onAccent, tokens.accent),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('shared actions keep an Android-sized touch target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: AppButton(
              label: 'Run command',
              icon: Icons.play_arrow_rounded,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(AstryxTokens.minimumTapTarget),
    );
  });

  testWidgets('shared surfaces are flat and do not use backdrop blur', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: AppSurface(child: Text('Device readiness'))),
      ),
    );

    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('Device readiness'), findsOneWidget);
  });
}

double _contrast(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = lighter == foreground ? background : foreground;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}
