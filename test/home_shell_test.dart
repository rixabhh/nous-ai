import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/app/theme/app_theme.dart';
import 'package:nous/core/db/app_database.dart';
import 'package:nous/core/models/chat_models.dart';
import 'package:nous/core/storage/prefs_provider.dart';
import 'package:nous/features/agent/data/cron_task_store.dart';
import 'package:nous/features/chat/application/chat_controller.dart';
import 'package:nous/features/chat/ui/home_shell.dart';
import 'package:nous/features/local_models/data/local_model_info.dart';
import 'package:nous/features/local_models/data/local_model_store.dart';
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

class _TestChatController extends ChatController {
  _TestChatController(super.ref);

  bool stopCalled = false;
  String? sentText;

  @override
  Future<void> sendMessage({
    required String text,
    List<AttachmentMeta> attachments = const [],
    bool Function()? isRequestActive,
  }) async {
    sentText = text;
  }

  @override
  void stopGeneration() {
    stopCalled = true;
    state = state.copyWith(isGenerating: false, clearStatus: true);
  }
}

class _ReadyLocalModelStore extends LocalModelStoreNotifier {
  @override
  LocalModelState build() => LocalModelState(
    activeModelId: 'local-ready',
    models: [
      LocalModelInfo(
        id: 'local-ready',
        name: 'Local model',
        filePath: '/model.gguf',
        fileSizeBytes: 1,
        type: LocalModelType.chatGguf,
        quantization: 'Q4_K_M',
        isLoadedInRam: true,
        importedAt: DateTime(2026),
      ),
    ],
  );
}

Future<(ProviderContainer, AppDatabase)> _container({
  ChatController Function(Ref)? chatController,
  LocalModelStoreNotifier Function()? localModelStore,
}) async {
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
      if (chatController != null)
        chatControllerProvider.overrideWith(chatController),
      if (localModelStore != null)
        localModelStoreProvider.overrideWith(localModelStore),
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
    expect(find.text('What would you like done?'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'Summarize my saved notes',
    );
    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();
    expect(find.text('No saved routines yet'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Summarize my saved notes'), findsOneWidget);
  });

  testWidgets(
    'first run explains required and optional setup in plain language',
    (tester) async {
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
          child: MaterialApp(theme: AppTheme.dark(), home: const HomeShell()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Connect AI service'), findsOneWidget);
      expect(find.text('AI service'), findsOneWidget);
      expect(find.text('Remote access'), findsOneWidget);
      expect(find.text('Optional'), findsOneWidget);
      expect(find.text('Coming later'), findsNWidgets(2));
      expect(
        tester.widget<TextField>(find.byType(TextField).first).enabled,
        isTrue,
      );
    },
  );

  testWidgets('running work exposes a persistent emergency stop', (
    tester,
  ) async {
    final (container, db) = await _container(
      chatController: _TestChatController.new,
    );
    final controller =
        container.read(chatControllerProvider.notifier) as _TestChatController;
    controller.state = const ChatState(
      demoMode: true,
      isGenerating: true,
      status: 'Preparing the next step…',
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

    expect(find.text('Nous is working'), findsOneWidget);
    expect(find.text('Stop now'), findsOneWidget);
    await tester.tap(find.text('Stop now'));
    await tester.pump();
    expect(controller.stopCalled, isTrue);
  });

  testWidgets('Home sends through the only ready on-device model', (
    tester,
  ) async {
    final (container, db) = await _container(
      chatController: _TestChatController.new,
      localModelStore: _ReadyLocalModelStore.new,
    );
    final controller =
        container.read(chatControllerProvider.notifier) as _TestChatController;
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
    await tester.enterText(find.byType(TextField).first, 'Use this model');
    await tester.ensureVisible(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();

    expect(controller.sentText, 'Use this model');
    expect(controller.state.currentMode, ChatMode.local);
    expect(find.text('Activity'), findsWidgets);
  });

  testWidgets('Home remains usable at 200 percent text on a compact screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 720));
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
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: HomeShell(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('What would you like done?'), findsOneWidget);
    expect(find.text('Connect AI service'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
    expect(find.text('What would you like done?'), findsNothing);
  });

  testWidgets('Activity remains usable at 200 percent text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 720));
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
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: HomeShell(conversationId: 'conversation-1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Connect an AI service to continue'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
