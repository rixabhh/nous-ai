import 'dart:convert';

import 'package:flutter/services.dart';

import '../../agent/domain/agent_tool.dart';
import 'automation_safety_channel.dart';

class ProviderAccessTools {
  const ProviderAccessTools._();

  static List<AgentTool> all({
    required String runId,
    required AutomationSafetyChannel channel,
  }) => [
    AgentTool(
      name: 'device_records',
      description:
          'Reads an approved, limited set of contacts, calendar events, images, calls, or SMS records, or creates one approved calendar event. Android asks for any missing permission.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'operation': {
            'type': 'string',
            'enum': [
              'listContacts',
              'listCalendar',
              'listImages',
              'listCalls',
              'listSms',
              'addCalendarEvent',
            ],
          },
          'startEpochMs': {'type': 'integer'},
          'endEpochMs': {'type': 'integer'},
          'calendarId': {'type': 'integer', 'minimum': 1},
          'title': {'type': 'string'},
          'location': {'type': 'string'},
          'description': {'type': 'string'},
        },
        'required': ['operation'],
        'additionalProperties': false,
      },
      risk: ToolRisk.external,
      run: (args) async {
        final operation = args['operation'] as String? ?? '';
        final arguments = Map<String, Object?>.from(args)..remove('operation');
        var response = await _access(channel, runId, operation, arguments);
        if (response.permissions.isNotEmpty) {
          final granted = await _requestPermissions(
            channel,
            response.permissions,
          );
          if (!granted) {
            return 'Device data blocked: permission was not granted.';
          }
          response = await _access(channel, runId, operation, arguments);
        }
        if (!response.allowed) {
          return 'Device data blocked: ${response.message}';
        }
        return response.rows.isEmpty
            ? response.message
            : '${response.message}\n${jsonEncode(response.rows)}';
      },
    ),
  ];

  static Future<_ProviderResponse> _access(
    AutomationSafetyChannel channel,
    String runId,
    String operation,
    Map<String, Object?> arguments,
  ) async {
    try {
      final raw = await channel.channel
          .invokeMapMethod<Object?, Object?>('accessProvider', {
            'runId': runId,
            'operation': operation,
            'arguments': arguments,
            'userApproved': true,
          });
      return _ProviderResponse.fromMap(raw);
    } on PlatformException {
      return const _ProviderResponse.unavailable();
    } on MissingPluginException {
      return const _ProviderResponse.unavailable();
    } on FormatException {
      return const _ProviderResponse.unavailable();
    }
  }

  static Future<bool> _requestPermissions(
    AutomationSafetyChannel channel,
    List<String> permissions,
  ) async {
    try {
      return await channel.channel.invokeMethod<bool>(
            'requestProviderPermissions',
            {'permissions': permissions},
          ) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

class _ProviderResponse {
  const _ProviderResponse({
    required this.allowed,
    required this.message,
    required this.permissions,
    required this.rows,
  });

  const _ProviderResponse.unavailable()
    : allowed = false,
      message = 'Android device data is unavailable.',
      permissions = const [],
      rows = const [];

  final bool allowed;
  final String message;
  final List<String> permissions;
  final List<Map<String, Object?>> rows;

  factory _ProviderResponse.fromMap(Map<Object?, Object?>? raw) {
    if (raw == null || raw['allowed'] is! bool || raw['message'] is! String) {
      throw const FormatException('Invalid provider response');
    }
    final permissionValues = raw['permissions'] as List? ?? const [];
    final rowValues = raw['rows'] as List? ?? const [];
    if (permissionValues.any((value) => value is! String) ||
        rowValues.any((value) => value is! Map)) {
      throw const FormatException('Invalid provider response values');
    }
    return _ProviderResponse(
      allowed: raw['allowed']! as bool,
      message: raw['message']! as String,
      permissions: permissionValues.cast<String>(),
      rows: rowValues
          .map((value) => Map<String, Object?>.from(value as Map))
          .toList(growable: false),
    );
  }
}
