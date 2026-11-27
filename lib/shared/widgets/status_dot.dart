import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';

enum StatusDotState { connected, error, reconnecting, idle }

/// Small colored status indicator (MCP connections, providers).
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.state, this.size = 8});

  final StatusDotState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      StatusDotState.connected => context.astryx.success,
      StatusDotState.error => context.astryx.error,
      StatusDotState.reconnecting => context.astryx.warning,
      StatusDotState.idle => context.astryx.textDisabled,
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
