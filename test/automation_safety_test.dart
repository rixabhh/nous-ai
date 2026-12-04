import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/automation/data/automation_safety_channel.dart';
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
}
