import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/automation/data/automation_safety_channel.dart';
import 'package:nous/features/automation/data/provider_access_tools.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'requests only native-declared permission then retries the same read',
    () async {
      const methodChannel = MethodChannel('com.nous.agent/provider-test');
      final calls = <MethodCall>[];
      var accessCount = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
            calls.add(call);
            if (call.method == 'requestProviderPermissions') return true;
            accessCount++;
            if (accessCount == 1) {
              return {
                'allowed': false,
                'message': 'Permission required',
                'permissions': ['android.permission.READ_CONTACTS'],
                'rows': <Object?>[],
              };
            }
            return {
              'allowed': true,
              'message': 'Read 1 approved device record.',
              'permissions': <Object?>[],
              'rows': [
                {'display_name': 'Asha', 'data1': '+91 555 0100'},
              ],
            };
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(methodChannel, null),
      );
      final tool = ProviderAccessTools.all(
        runId: 'run-3',
        channel: const AutomationSafetyChannel(channel: methodChannel),
      ).single;

      final result = await tool.run({'operation': 'listContacts'});

      expect(result, contains('Asha'));
      expect(calls.map((call) => call.method), [
        'accessProvider',
        'requestProviderPermissions',
        'accessProvider',
      ]);
      expect((calls[1].arguments as Map)['permissions'], [
        'android.permission.READ_CONTACTS',
      ]);
    },
  );

  test('malformed provider response fails closed', () async {
    const methodChannel = MethodChannel('com.nous.agent/provider-bad-test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          methodChannel,
          (call) async => {'allowed': true, 'message': 7},
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, null),
    );
    final tool = ProviderAccessTools.all(
      runId: 'run-3',
      channel: const AutomationSafetyChannel(channel: methodChannel),
    ).single;

    expect(
      await tool.run({'operation': 'listContacts'}),
      contains('unavailable'),
    );
  });
}
