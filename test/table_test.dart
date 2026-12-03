import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nous/app/theme/app_theme.dart';
import 'package:nous/core/db/app_database.dart';
import 'package:nous/features/chat/ui/widgets/message_bubble.dart';

void main() {
  testWidgets(
    'renders table inside MessageBubble with left-to-right horizontal scrolling',
    (tester) async {
      const content = '''
Here is the fork repository list you requested:

| Name | User name | Description | Status |
| :--- | :--- | :--- | :--- |
| Nous Core | rixabhh | Autonomous Android agent runtime | Active |
| Workflow Kit | community | Reusable task automation examples | Stable |
| Local Runtime | nous-ai | On-device GGUF inference adapter | Updated |

Let me know if you need anything else!
''';

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: MessageBubble(
                  message: Message(
                    id: 'msg-table-1',
                    conversationId: 'conv-1',
                    role: 'assistant',
                    content: content,
                    createdAt: DateTime.now(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('3 rows · 4 columns'), findsOneWidget);
      expect(find.byTooltip('View full table'), findsOneWidget);
      expect(find.byTooltip('Copy table'), findsOneWidget);
      for (final button in find.byType(IconButton).evaluate()) {
        expect(
          tester.getSize(find.byWidget(button.widget)).height,
          greaterThanOrEqualTo(48),
        );
      }

      // Check that repository names are rendered cleanly
      expect(find.text('Nous Core'), findsOneWidget);
      expect(find.text('Workflow Kit'), findsOneWidget);
      expect(find.text('Local Runtime'), findsOneWidget);

      // Check cell sizes: height should be single line (~16-25px), NOT 100+px tall
      final cellFinder = find.text('Nous Core');
      final cellSize = tester.getSize(cellFinder);
      expect(cellSize.height, lessThan(35));

      // Check horizontal scroll view exists
      final scrollViews = find.byType(SingleChildScrollView);
      bool hasHorizontalScroll = false;
      for (final s in scrollViews.evaluate()) {
        final w = s.widget as SingleChildScrollView;
        if (w.scrollDirection == Axis.horizontal) {
          hasHorizontalScroll = true;
          break;
        }
      }
      expect(hasHorizontalScroll, isTrue);

      // Test swiping horizontally on the table
      final tableFinder = find.byType(Table);
      expect(tableFinder, findsOneWidget);
      await tester.drag(
        tableFinder,
        const Offset(-150, 0),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
    },
  );
}
