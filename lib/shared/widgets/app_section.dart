import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';

/// Groups related content with spacing before adding another surface.
class AppSection extends StatelessWidget {
  const AppSection({
    super.key,
    required this.child,
    this.title,
    this.description,
    this.trailing,
  });

  final String? title;
  final String? description;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null || description != null || trailing != null) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    if (description != null) ...[
                      const SizedBox(height: AstryxTokens.space1),
                      Text(
                        description!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.astryx.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AstryxTokens.space3),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: AstryxTokens.space3),
        ],
        child,
      ],
    );
  }
}
