import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/app/theme/app_theme.dart';
import 'package:nous/features/agent/domain/agent_event.dart';
import 'package:nous/features/chat/ui/widgets/agent_timeline.dart';

void main() {
  testWidgets('action timeline uses readable labels without raw arguments', (
    tester,
  ) async {
    final step = AgentStep(
      type: 'toolCall',
      timestamp: DateTime(2026),
      toolName: 'search_documents',
      argumentsJson: '{"private":"value"}',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: AgentTimeline(steps: [step])),
      ),
    );

    expect(find.text('Actions'), findsOneWidget);
    expect(find.text('1 action completed'), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);

    await tester.tap(find.text('Actions'));
    await tester.pump();

    expect(find.text('Used search documents'), findsOneWidget);
    expect(find.text('⚡'), findsNothing);
  });
}
