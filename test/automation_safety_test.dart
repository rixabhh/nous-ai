import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/automation/data/automation_safety_channel.dart';
import 'package:nous/features/automation/data/android_intent_tools.dart';
import 'package:nous/features/automation/domain/automation_safety.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'sends bounded run and classified action arguments to native gate',
    () async {
      const channel = MethodChannel('com.nous.agent/automation-safety-test');
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return {
              'allowed': true,
              'code': 'OK',
              'message': 'Allowed',
              'stopped': false,
              'runId': 'run-1',
              'remainingActions': 4,
              'deadlineEpochMs': 1796270520000,
            };
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      const safety = AutomationSafetyChannel(channel: channel);

      final started = await safety.beginRun(
        runId: 'run-1',
        actionLimit: 5,
        duration: const Duration(seconds: 30),
      );
      await safety.authorizeAction(
        runId: 'run-1',
        risk: AutomationRisk.highImpact,
        targetPackage: 'com.example.notes',
        userApproved: true,
      );

      expect(
        started.deadline,
        DateTime.fromMillisecondsSinceEpoch(1796270520000),
      );
      expect(calls.first.method, 'beginRun');
      expect(calls.first.arguments, {
        'runId': 'run-1',
        'actionLimit': 5,
        'durationMs': 30000,
      });
      expect(calls.last.method, 'authorizeAction');
      expect(calls.last.arguments, {
        'runId': 'run-1',
        'risk': 'highImpact',
        'targetPackage': 'com.example.notes',
        'declaredSensitive': false,
        'userApproved': true,
      });
    },
  );

  test('malformed or missing native responses fail closed', () async {
    const channel = MethodChannel(
      'com.nous.agent/automation-safety-unavailable',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (call) async => {
            'allowed': true,
            'code': 'ACTIVE',
            'message': 'Active',
            'stopped': false,
            'runId': 7,
          },
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final decision = await const AutomationSafetyChannel(
      channel: channel,
    ).status();

    expect(decision.allowed, isFalse);
    expect(decision.stopped, isTrue);
    expect(decision.code, 'UNAVAILABLE');
  });

  test('sends only normalized intent operation data to native', () async {
    const channel = MethodChannel('com.nous.agent/intent-test');
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          captured = call;
          return {
            'allowed': true,
            'code': 'INTENT_STARTED',
            'message': 'Opened the map.',
            'stopped': false,
            'runId': 'run-2',
            'remainingActions': 14,
            'deadlineEpochMs': 1796270520000,
          };
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final result = await const AutomationSafetyChannel(channel: channel)
        .executeIntent(
          runId: 'run-2',
          operation: 'openMap',
          arguments: const {'query': 'Bengaluru airport'},
        );

    expect(result.allowed, isTrue);
    expect(captured?.method, 'executeIntent');
    expect(captured?.arguments, {
      'runId': 'run-2',
      'operation': 'openMap',
      'arguments': {'query': 'Bengaluru airport'},
      'userApproved': true,
    });

    final tool = AndroidIntentTools.all(
      runId: 'run-2',
      channel: const AutomationSafetyChannel(channel: channel),
    ).single;
    expect(tool.risk.name, 'destructive');
    expect(
      await tool.run({'operation': 'openMap', 'query': 'Bengaluru airport'}),
      'Opened the map.',
    );
  });
}
