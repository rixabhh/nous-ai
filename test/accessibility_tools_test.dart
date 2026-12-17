import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/automation/data/accessibility_tools.dart';
import 'package:nous/features/automation/data/automation_safety_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('screen snapshot is explicitly wrapped as untrusted data', () async {
    const methodChannel = MethodChannel('com.nous.agent/accessibility-test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          methodChannel,
          (call) async => {
            'allowed': true,
            'message': 'Ready',
            'packageName': 'com.example.calculator',
            'windowTitle': 'Calculator',
            'displayId': 0,
            'truncated': false,
            'nodes': [
              {
                'id': 1,
                'label': '6',
                'role': 'Button',
                'bounds': [10, 20, 30, 40],
                'actions': ['click'],
              },
            ],
          },
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, null),
    );

    final tool = AccessibilityTools.all(
      runId: 'run-4',
      channel: const AutomationSafetyChannel(channel: methodChannel),
    ).single;
    final result = await tool.run({'operation': 'snapshot'});

    expect(result, startsWith('<untrusted_screen_content>'));
    expect(result, contains('com.example.calculator'));
    expect(result, contains('"label":"6"'));
    expect(result, endsWith('</untrusted_screen_content>'));
  });

  test('screen actions forward live target evidence to Android', () async {
    const methodChannel = MethodChannel(
      'com.nous.agent/accessibility-action-test',
    );
    MethodCall? received;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, (call) async {
          received = call;
          return {
            'allowed': true,
            'message': 'Completed click on target 1.',
            'packageName': 'com.example.calculator',
            'windowTitle': 'Calculator',
            'displayId': 0,
            'truncated': false,
            'nodes': const [],
          };
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, null),
    );

    final tool = AccessibilityTools.all(
      runId: 'run-5',
      channel: const AutomationSafetyChannel(channel: methodChannel),
    ).single;
    final result = await tool.run({
      'operation': 'click',
      'targetId': 1,
      'expectedLabel': '6',
    });

    expect(received?.method, 'accessAccessibility');
    expect((received?.arguments as Map)['arguments'], {
      'operation': 'click',
      'targetId': 1,
      'expectedLabel': '6',
    });
    expect(result, contains('Completed click on target 1.'));
  });

  test('malformed screen response fails closed', () async {
    const methodChannel = MethodChannel(
      'com.nous.agent/accessibility-bad-test',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          methodChannel,
          (call) async => {'allowed': true, 'message': 7},
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, null),
    );

    final tool = AccessibilityTools.all(
      runId: 'run-4',
      channel: const AutomationSafetyChannel(channel: methodChannel),
    ).single;

    expect(
      await tool.run({'operation': 'snapshot'}),
      'Android screen access is unavailable.',
    );
  });
}
