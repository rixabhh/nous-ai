import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/app/theme/app_theme.dart';
import 'package:nous/core/db/app_database.dart';
import 'package:nous/core/storage/prefs_provider.dart';
import 'package:nous/features/agent/data/cron_task_store.dart';
import 'package:nous/features/chat/application/chat_controller.dart';
import 'package:nous/features/chat/ui/home_shell.dart';
import 'package:nous/features/mcp/application/mcp_controller.dart';
import 'package:nous/features/mcp/data/mcp_connection_manager.dart';
import 'package:nous/features/telegram/telegram_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TelegramNotifier extends TelegramServiceNotifier {
  @override
  TelegramServiceState build() =>
      const TelegramServiceState(status: TelegramBridgeStatus.disabled);

  @override
  Future<void> startPolling() async {}

  @override
  void stopPolling() {}
}

class _McpNotifier extends McpConnectionsNotifier {
  @override
  Map<String, McpConnection> build() => const {};

  @override
  Future<void> connectEnabled() async {}
}

class _CronNotifier extends CronTaskNotifier {
  @override
  List<CronTask> build() => const [];
}

Future<(ProviderContainer, AppDatabase)> _container() async {
  SharedPreferences.setMockInitialValues({
    'onboarding_done': true,
    'telegram_bridge_enabled': false,
  });
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      telegramServiceProvider.overrideWith(_TelegramNotifier.new),
      mcpConnectionsProvider.overrideWith(_McpNotifier.new),
      cronTaskProvider.overrideWith(_CronNotifier.new),
    ],
  );
  return (container, db);
}

void main() {
  testWidgets('uses bottom navigation and preserves Home draft on phones', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (container, db) = await _container();
    container.read(chatControllerProvider.notifier).state = const ChatState(
      demoMode: true,
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('What should Nous do?'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'Summarize my saved notes',
    );
    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();
    expect(find.text('No compiled skills yet'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Summarize my saved notes'), findsOneWidget);
  });

  testWidgets('uses a labeled navigation rail on expanded layouts', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (container, db) = await _container();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('conversation deep links open the Activity workspace', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (container, db) = await _container();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const HomeShell(conversationId: 'conversation-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Activity'), findsWidgets);
    expect(find.byTooltip('Conversation history'), findsOneWidget);
    expect(find.text('What should Nous do?'), findsNothing);
  });
}
