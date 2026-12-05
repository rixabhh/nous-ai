import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nous/app/theme/app_theme.dart';
import 'package:nous/core/db/app_database.dart';
import 'package:nous/core/storage/prefs_provider.dart';
import 'package:nous/features/agent/data/markdown_memory_store.dart';
import 'package:nous/features/hardware/application/hardware_profile_provider.dart';
import 'package:nous/features/hardware/domain/hardware_profile.dart';
import 'package:nous/features/local_models/data/local_model_store.dart';
import 'package:nous/features/onboarding/onboarding_screen.dart';
import 'package:nous/features/providers/application/providers_controller.dart';
import 'package:nous/features/settings/ui/settings_screen.dart';
import 'package:nous/features/settings/ui/provider_edit_screen.dart';
import 'package:nous/features/settings/ui/providers_settings_screen.dart';
import 'package:nous/features/settings/ui/local_models_screen.dart';
import 'package:nous/features/settings/ui/storage_settings_screen.dart';
import 'package:nous/features/telegram/telegram_service.dart';

class _DisabledTelegramNotifier extends TelegramServiceNotifier {
  @override
  TelegramServiceState build() => const TelegramServiceState();

  @override
  Future<void> startPolling() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('onboarding explains the product in plain language at 200%', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Tell Nous what you want done'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.textContaining('API'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'settings leads with user tasks and keeps advanced terms hidden',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        'telegram_bridge_enabled': false,
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          providerConfigsProvider.overrideWith((ref) => Stream.value(const [])),
          telegramServiceProvider.overrideWith(_DisabledTelegramNotifier.new),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Connect an AI service'), findsOneWidget);
      expect(find.text('Run on this device'), findsOneWidget);
      expect(find.text('Remote access'), findsOneWidget);
      expect(find.text('MCP Servers'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump();
    },
  );

  testWidgets('full access requires one local confirmation then persists', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const StorageSettingsScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.ensureVisible(find.text('Full access'));
    await tester.tap(find.text('Full access'));
    await tester.pumpAndSettle();

    expect(find.text('Turn on full access?'), findsOneWidget);
    await tester.tap(find.text('Turn on full access'));
    await tester.pumpAndSettle();

    expect(prefs.getString('confirm_policy'), 'fullAccess');
    expect(tester.takeException(), isNull);
  });

  test('turning off memory updates removes memory mutation tools', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(
      container.read(markdownMemoryProvider.notifier).buildTools(),
      isNotEmpty,
    );
    await container.read(markdownMemoryProvider.notifier).setAutoEvolve(false);
    expect(
      container.read(markdownMemoryProvider.notifier).buildTools(),
      isEmpty,
    );
  });

  testWidgets('provider list treats a keyless custom endpoint as ready', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final config = ProviderConfig(
      id: 'local',
      type: 'custom',
      name: 'Home server',
      baseUrl: 'http://192.168.1.5:11434/v1',
      defaultModel: 'qwen3',
      paramsJson: '{}',
      isDefault: true,
      hasKey: false,
      priorityOrder: 0,
      supportsVision: false,
      supportsJsonSchema: false,
      maxContextTokens: 32768,
      cooldownUntilEpoch: 0,
      isEnabled: true,
      createdAt: DateTime.utc(2026),
    );
    final cooling = ProviderConfig(
      id: 'hosted',
      type: 'openai',
      name: 'Backup service',
      baseUrl: 'https://api.openai.com/v1',
      defaultModel: 'gpt-4o',
      paramsJson: '{}',
      isDefault: false,
      hasKey: true,
      priorityOrder: 1,
      supportsVision: true,
      supportsJsonSchema: true,
      maxContextTokens: 65536,
      cooldownUntilEpoch:
          DateTime.now()
              .add(const Duration(minutes: 2))
              .millisecondsSinceEpoch ~/
          1000,
      isEnabled: true,
      createdAt: DateTime.utc(2026),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          providerConfigsProvider.overrideWith(
            (ref) => Stream.value([config, cooling]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const ProvidersSettingsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Primary'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Home server'), findsOneWidget);
    expect(find.text('32K context'), findsOneWidget);
    expect(find.textContaining('Retry in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('provider model capabilities stay understandable at 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final config = ProviderConfig(
      id: 'hosted',
      type: 'openai',
      name: 'Primary service',
      baseUrl: 'https://api.openai.com/v1',
      defaultModel: 'gpt-4o',
      paramsJson: '{}',
      isDefault: true,
      hasKey: true,
      priorityOrder: 0,
      supportsVision: true,
      supportsJsonSchema: true,
      maxContextTokens: 65536,
      cooldownUntilEpoch: 0,
      isEnabled: true,
      createdAt: DateTime.utc(2026),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          providerConfigsProvider.overrideWith((ref) => Stream.value([config])),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const ProviderEditScreen(configId: 'hosted'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Connection and model details'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Connection and model details'));
    await tester.pumpAndSettle();

    expect(find.text('Model understands images'), findsOneWidget);
    expect(find.text('Model supports structured actions'), findsOneWidget);
    expect(find.text('Maximum context'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('local model discovery follows the live device profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final profile = HardwareProfile(
      capturedAt: DateTime.utc(2026),
      androidSdkInt: 36,
      manufacturer: 'Samsung',
      model: 'Galaxy Tab',
      socModel: 'Test SoC',
      supportedAbis: ['arm64-v8a'],
      memory: const MemoryProfile(
        totalBytes: 1024 * 1024 * 1024,
        availableBytes: 900 * 1024 * 1024,
        lowMemoryThresholdBytes: 128 * 1024 * 1024,
        lowMemory: false,
        lowRamDevice: true,
      ),
      storage: const StorageProfile(
        totalBytes: 16 * 1024 * 1024 * 1024,
        availableBytes: 8 * 1024 * 1024 * 1024,
      ),
      cpu: CpuProfile(
        logicalCoreCount: 4,
        cores: const [
          CpuCoreProfile(id: 0, maxFrequencyKhz: 1800000),
          CpuCoreProfile(id: 1, maxFrequencyKhz: 1800000),
          CpuCoreProfile(id: 2, maxFrequencyKhz: 2400000),
          CpuCoreProfile(id: 3, maxFrequencyKhz: 2400000),
        ],
        features: const {'asimd'},
      ),
      vulkan: const VulkanProfile(supported: false),
      thermalStatus: ThermalStatus.none,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          hardwareProfileProvider.overrideWith((ref) async => profile),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const LocalModelsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ready for local AI'), findsOneWidget);
    expect(
      find.text('Recommended for everyday work: Qwen2.5 0.5B'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('2 compatible models'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('2 compatible models'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'a restarted app never reports a model as still loaded in RAM',
    () async {
      SharedPreferences.setMockInitialValues({
        'nous_local_models_json': jsonEncode([
          {
            'id': 'persisted-model',
            'name': 'model.gguf',
            'filePath': '/missing/model.gguf',
            'fileSizeBytes': 1,
            'type': 'chatGguf',
            'quantization': 'Q4_K_M',
            'isLoadedInRam': true,
            'importedAt': DateTime(2026).toIso8601String(),
          },
        ]),
        'nous_active_local_model_id': 'persisted-model',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final persisted = container
          .read(localModelStoreProvider)
          .models
          .singleWhere((model) => model.id == 'persisted-model');

      expect(persisted.isLoadedInRam, isFalse);
    },
  );
}
