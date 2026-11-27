import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';

/// Flat Astryx surface with an optional Material interaction layer.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.color,
    this.border,
    this.shadow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? color;
  final Border? border;
  final bool shadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final radius =
        borderRadius ?? BorderRadius.circular(AstryxTokens.radiusContainer);
    final decoration = BoxDecoration(
      color: color ?? tokens.surface,
      borderRadius: radius,
      border: border ?? (shadow ? null : Border.all(color: tokens.border)),
      boxShadow: shadow ? tokens.shadowLow : null,
    );

    Widget content = Container(
      padding: padding ?? const EdgeInsets.all(AstryxTokens.space4),
      decoration: decoration,
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: decoration,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: padding ?? const EdgeInsets.all(AstryxTokens.space4),
              child: child,
            ),
          ),
        ),
      );
    }

    return Container(margin: margin, child: content);
  }
}
