import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';

/// Consistent page heading for top-level and detail surfaces.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String? description;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: AstryxTokens.space3),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineLarge),
              if (description != null) ...[
                const SizedBox(height: AstryxTokens.space1),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                    description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.astryx.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(width: AstryxTokens.space4),
          Wrap(
            spacing: AstryxTokens.space2,
            runSpacing: AstryxTokens.space2,
            children: actions,
          ),
        ],
      ],
    );
  }
}
