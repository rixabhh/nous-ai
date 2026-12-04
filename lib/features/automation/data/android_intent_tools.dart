import '../../agent/domain/agent_tool.dart';
import 'automation_safety_channel.dart';

class AndroidIntentTools {
  const AndroidIntentTools._();

  static List<AgentTool> all({
    required String runId,
    required AutomationSafetyChannel channel,
  }) => [
    AgentTool(
      name: 'android_action',
      description:
          'Opens an Android app, link, draft, dialer, settings page, alarm/timer confirmation, map, media link, or an explicit package-scoped broadcast. It never sends a message or places a call automatically.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'operation': {
            'type': 'string',
            'enum': [
              'launchApp',
              'openLink',
              'composeEmail',
              'composeSms',
              'dial',
              'openSettings',
              'setAlarm',
              'setTimer',
              'openMap',
              'openMedia',
              'sendBroadcast',
            ],
          },
          'packageName': {'type': 'string'},
          'uri': {'type': 'string'},
          'target': {'type': 'string'},
          'subject': {'type': 'string'},
          'body': {'type': 'string'},
          'page': {
            'type': 'string',
            'enum': [
              'accessibility',
              'bluetooth',
              'display',
              'location',
              'notifications',
              'security',
              'wifi',
              'wireless',
            ],
          },
          'hour': {'type': 'integer', 'minimum': 0, 'maximum': 23},
          'minutes': {'type': 'integer', 'minimum': 0, 'maximum': 59},
          'durationSeconds': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 86400,
          },
          'label': {'type': 'string'},
          'query': {'type': 'string'},
          'action': {'type': 'string'},
          'extras': {
            'type': 'object',
            'additionalProperties': {'type': 'string'},
          },
        },
        'required': ['operation'],
        'additionalProperties': false,
      },
      risk: ToolRisk.destructive,
      run: (args) async {
        final operation = args['operation'] as String? ?? '';
        final arguments = Map<String, Object?>.from(args)..remove('operation');
        final decision = await channel.executeIntent(
          runId: runId,
          operation: operation,
          arguments: arguments,
        );
        return decision.allowed
            ? decision.message
            : 'Android action blocked: ${decision.message}';
      },
    ),
  ];
}
