import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/automation_safety.dart';

class AutomationSafetyChannel {
  const AutomationSafetyChannel({
    this.channel = const MethodChannel('com.nous.agent/automation-safety'),
  });

  final MethodChannel channel;

  Future<AutomationSafetyDecision> beginRun({
    required String runId,
    int actionLimit = 15,
    Duration duration = const Duration(minutes: 2),
  }) => _invoke('beginRun', {
    'runId': runId,
    'actionLimit': actionLimit,
    'durationMs': duration.inMilliseconds,
  });

  Future<AutomationSafetyDecision> authorizeAction({
    required String runId,
    required AutomationRisk risk,
    required String targetPackage,
    bool declaredSensitive = false,
    bool userApproved = false,
  }) => _invoke('authorizeAction', {
    'runId': runId,
    'risk': risk.wireName,
    'targetPackage': targetPackage,
    'declaredSensitive': declaredSensitive,
    'userApproved': userApproved,
  });

  Future<AutomationSafetyDecision> finishRun(String runId) =>
      _invoke('finishRun', {'runId': runId});

  Future<AutomationSafetyDecision> emergencyStop({
    String reason = 'User stopped automation',
  }) => _invoke('emergencyStop', {'reason': reason});

  Future<AutomationSafetyDecision> status() => _invoke('status');

  Future<AutomationSafetyDecision> executeIntent({
    required String runId,
    required String operation,
    required Map<String, Object?> arguments,
    bool userApproved = true,
  }) => _invoke('executeIntent', {
    'runId': runId,
    'operation': operation,
    'arguments': arguments,
    'userApproved': userApproved,
  });

  Future<AutomationSafetyDecision> _invoke(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      final value = await channel.invokeMapMethod<Object?, Object?>(
        method,
        arguments,
      );
      if (value == null) return AutomationSafetyDecision.unavailable;
      return AutomationSafetyDecision.fromMap(value);
    } on MissingPluginException {
      return AutomationSafetyDecision.unavailable;
    } on PlatformException {
      return AutomationSafetyDecision.unavailable;
    } on FormatException {
      return AutomationSafetyDecision.unavailable;
    }
  }
}

final automationSafetyProvider = Provider<AutomationSafetyChannel>(
  (ref) => const AutomationSafetyChannel(),
);
