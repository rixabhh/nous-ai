import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/astryx_tokens.dart';
import 'app_button.dart';
import 'app_surface.dart';

enum ConfirmResult { allow, deny }

class ConfirmActionSheet extends StatelessWidget {
  const ConfirmActionSheet({
    super.key,
    required this.title,
    required this.description,
    this.arguments,
  });

  final String title;
  final String description;
  final Map<String, dynamic>? arguments;

  static Future<ConfirmResult> show(
    BuildContext context, {
    required String title,
    required String description,
    Map<String, dynamic>? arguments,
  }) async {
    HapticFeedback.mediumImpact();
    final result = await showModalBottomSheet<ConfirmResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ConfirmActionSheet(
        title: title,
        description: description,
        arguments: arguments,
      ),
    );
    return result ?? ConfirmResult.deny;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.approval_outlined,
              size: 28,
              color: context.astryx.textSecondary,
            ),
            const SizedBox(height: AstryxTokens.space4),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AstryxTokens.space2),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: context.astryx.textSecondary,
              ),
            ),
            if (arguments != null && arguments!.isNotEmpty) ...[
              const SizedBox(height: AstryxTokens.space5),
              AppSurface(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  title: const Text('Review technical details'),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: SelectableText(
                        const JsonEncoder.withIndent('  ').convert(arguments),
                        style: AppTheme.mono(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AstryxTokens.space6),
            AppButton(
              label: 'Approve action',
              icon: Icons.check_rounded,
              expanded: true,
              onPressed: () {
                HapticFeedback.selectionClick();
                Navigator.pop(context, ConfirmResult.allow);
              },
            ),
            const SizedBox(height: AstryxTokens.space3),
            AppButton(
              label: 'Not now',
              variant: AppButtonVariant.outlined,
              expanded: true,
              onPressed: () => Navigator.pop(context, ConfirmResult.deny),
            ),
          ],
        ),
      ),
    );
  }
}
