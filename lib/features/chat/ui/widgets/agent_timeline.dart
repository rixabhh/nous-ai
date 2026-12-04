import 'package:flutter/material.dart';
import 'package:nous/app/theme/astryx_tokens.dart';
import 'package:nous/features/agent/domain/agent_event.dart';
import 'package:nous/shared/widgets/app_icons.dart';

/// A compact, human-readable summary of actions used for a response.
class AgentTimeline extends StatefulWidget {
  const AgentTimeline({super.key, required this.steps, this.running = false});

  final List<AgentStep> steps;
  final bool running;

  @override
  State<AgentTimeline> createState() => _AgentTimelineState();
}

class _AgentTimelineState extends State<AgentTimeline> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty && !widget.running) {
      return const SizedBox.shrink();
    }

    final tokens = context.astryx;
    final theme = Theme.of(context);
    final lastStep = widget.steps.lastOrNull;
    final actionCount = widget.steps
        .where((step) => step.type == 'toolCall')
        .length;
    final status = widget.running
        ? switch (lastStep?.type) {
            'toolCall' => 'Using ${_toolLabel(lastStep?.toolName)}…',
            'observation' => 'Reviewing the result…',
            _ => 'Preparing the next step…',
          }
        : '$actionCount action${actionCount == 1 ? '' : 's'} completed';

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        constraints: const BoxConstraints(maxWidth: 760),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: !widget.running,
              expanded: _expanded,
              liveRegion: widget.running,
              label: 'Actions. $status',
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: widget.running
                    ? null
                    : () => setState(() => _expanded = !_expanded),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.running ? AppIcons.zap : AppIcons.checkCircle2,
                          size: 20,
                          color: widget.running
                              ? tokens.accent
                              : tokens.success,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Actions',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: tokens.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                status,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (widget.running)
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: tokens.accent,
                            ),
                          )
                        else
                          Icon(
                            _expanded
                                ? AppIcons.chevronUp
                                : AppIcons.chevronDown,
                            size: 20,
                            color: tokens.textSecondary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_expanded && widget.steps.isNotEmpty) ...[
              Divider(height: 1, color: tokens.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final step in widget.steps) _StepRow(step: step),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});

  final AgentStep step;

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final theme = Theme.of(context);
    final (icon, color) = switch (step.type) {
      'toolCall' => (AppIcons.zap, tokens.accent),
      'observation' when step.isError => (AppIcons.alertCircle, tokens.error),
      'observation' => (AppIcons.checkCircle2, tokens.success),
      'denied' => (Icons.block_rounded, tokens.warning),
      'error' => (AppIcons.alertCircle, tokens.error),
      _ => (Icons.circle_outlined, tokens.textSecondary),
    };
    final detail = switch (step.type) {
      'toolCall' => 'Used ${_toolLabel(step.toolName)}',
      'observation' when step.toolName == 'generate_image' => 'Image created',
      'observation' when step.isError => step.result ?? 'Action failed',
      'observation' => 'Action completed',
      'denied' => 'Permission not granted for ${_toolLabel(step.toolName)}',
      'error' => step.text ?? step.result ?? 'Action failed',
      _ => step.text ?? '',
    };

    if (detail.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              detail,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: step.isError ? tokens.error : tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _toolLabel(String? toolName) {
  if (toolName == 'android_action') return 'Android action';
  final label = (toolName ?? 'an action').replaceAll('_', ' ').trim();
  return label.isEmpty ? 'an action' : label;
}
