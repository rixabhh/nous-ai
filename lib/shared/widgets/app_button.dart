import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';

enum AppButtonVariant { primary, secondary, outlined, text, danger }

/// Nous action button using Material behavior and Astryx role tokens.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expanded = false,
    this.danger = false,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expanded;
  final bool danger;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final effectiveVariant = danger ? AppButtonVariant.danger : variant;
    final largeText = MediaQuery.textScalerOf(context).scale(14) >= 21;
    final labelWidget = Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    );
    final child = icon == null
        ? labelWidget
        : largeText
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(height: AstryxTokens.space1),
              labelWidget,
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: AstryxTokens.space2),
              Flexible(child: labelWidget),
            ],
          );

    final button = switch (effectiveVariant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonVariant.secondary => FilledButton.tonal(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: onPressed, child: child),
      AppButtonVariant.danger => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: context.astryx.error,
          foregroundColor: Theme.of(context).colorScheme.onError,
        ),
        child: child,
      ),
    };

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
