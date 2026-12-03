import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';

enum AppStatus { neutral, info, success, warning, error }

/// Compact status label that never relies on color alone.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.status,
    this.icon,
    this.onTap,
  });

  final String label;
  final AppStatus status;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final (foreground, background, defaultIcon) = switch (status) {
      AppStatus.neutral => (
        tokens.textSecondary,
        tokens.interactive,
        Icons.remove_circle_outline_rounded,
      ),
      AppStatus.info => (
        tokens.textInfo,
        tokens.infoMuted,
        Icons.info_outline_rounded,
      ),
      AppStatus.success => (
        tokens.textSuccess,
        tokens.successMuted,
        Icons.check_circle_outline_rounded,
      ),
      AppStatus.warning => (
        tokens.textWarning,
        tokens.warningMuted,
        Icons.warning_amber_rounded,
      ),
      AppStatus.error => (
        tokens.textError,
        tokens.errorMuted,
        Icons.error_outline_rounded,
      ),
    };
    final radius = BorderRadius.circular(AstryxTokens.radiusFull);
    final largeText = MediaQuery.textScalerOf(context).scale(14) >= 21;
    final labelWidget = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: largeText ? TextAlign.center : TextAlign.start,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: foreground),
      ),
    );
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AstryxTokens.space3,
        vertical: AstryxTokens.space1Half,
      ),
      child: largeText
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon ?? defaultIcon, size: 16, color: foreground),
                const SizedBox(height: AstryxTokens.space1),
                labelWidget,
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon ?? defaultIcon, size: 16, color: foreground),
                const SizedBox(width: AstryxTokens.space1Half),
                labelWidget,
              ],
            ),
    );

    return Semantics(
      label: '$label status',
      button: onTap != null,
      child: Material(
        color: background,
        borderRadius: radius,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AstryxTokens.minimumTapTarget,
                  ),
                  child: content,
                ),
              ),
      ),
    );
  }
}
