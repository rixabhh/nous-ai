enum AutomationRisk {
  observe('observe'),
  interact('interact'),
  highImpact('highImpact');

  const AutomationRisk(this.wireName);

  final String wireName;
}

class AutomationSafetyDecision {
  const AutomationSafetyDecision({
    required this.allowed,
    required this.code,
    required this.message,
    required this.stopped,
    this.runId,
    this.remainingActions,
    this.deadline,
  });

  final bool allowed;
  final String code;
  final String message;
  final bool stopped;
  final String? runId;
  final int? remainingActions;
  final DateTime? deadline;

  factory AutomationSafetyDecision.fromMap(Map<Object?, Object?> value) {
    final allowed = value['allowed'];
    final code = value['code'];
    final message = value['message'];
    final stopped = value['stopped'];
    final runId = value['runId'];
    final remainingActions = value['remainingActions'];
    final deadlineEpochMs = value['deadlineEpochMs'];
    if (allowed is! bool ||
        code is! String ||
        message is! String ||
        stopped is! bool ||
        (runId != null && runId is! String) ||
        (remainingActions != null &&
            (remainingActions is! int || remainingActions < 0)) ||
        (deadlineEpochMs != null &&
            (deadlineEpochMs is! int ||
                deadlineEpochMs.abs() > 8640000000000000))) {
      throw const FormatException('Invalid automation safety decision');
    }
    return AutomationSafetyDecision(
      allowed: allowed,
      code: code,
      message: message,
      stopped: stopped,
      runId: runId as String?,
      remainingActions: remainingActions as int?,
      deadline: deadlineEpochMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deadlineEpochMs as int),
    );
  }

  static const unavailable = AutomationSafetyDecision(
    allowed: false,
    code: 'UNAVAILABLE',
    message: 'Android automation safety is unavailable on this device.',
    stopped: true,
  );
}
