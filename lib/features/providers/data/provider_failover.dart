import '../../../core/models/chat_models.dart';
import '../domain/ai_provider.dart';

class ProviderAttempt {
  const ProviderAttempt({
    required this.provider,
    required this.model,
    required this.params,
    this.isLocal = false,
  });

  final AIProvider provider;
  final String model;
  final GenerationParams params;
  final bool isLocal;
}

typedef LocalProviderFallback = Future<ProviderAttempt?> Function();
typedef ProviderCooldownWriter =
    Future<void> Function(String configId, int untilEpoch);

/// Retries only before output starts, so a failover never duplicates an answer.
class FailoverAIProvider implements AIProvider {
  FailoverAIProvider({
    required List<ProviderAttempt> attempts,
    required this.writeCooldown,
    this.localFallback,
    this.unavailableMessage,
    DateTime Function()? now,
  }) : _attempts = List.unmodifiable(attempts),
       _now = now ?? DateTime.now;

  final List<ProviderAttempt> _attempts;
  final ProviderCooldownWriter writeCooldown;
  final LocalProviderFallback? localFallback;
  final String? unavailableMessage;
  final DateTime Function() _now;
  final Set<String> _unavailable = {};

  @override
  String get configId => _attempts.firstOrNull?.provider.configId ?? 'failover';

  @override
  String get displayName =>
      _attempts.firstOrNull?.provider.displayName ?? 'Nous';

  @override
  bool get supportsTools => _attempts.any((a) => a.provider.supportsTools);

  @override
  bool get supportsVision => _attempts.any((a) => a.provider.supportsVision);

  @override
  Future<List<String>> listModels() =>
      _attempts.firstOrNull?.provider.listModels() ?? Future.value(const []);

  @override
  Stream<ChatStreamEvent> streamMessage(ChatRequest request) async* {
    final attempts = _attempts
        .where((attempt) => !_unavailable.contains(attempt.provider.configId))
        .toList();
    var localResolved = false;
    StreamErrorEvent? lastFailure;
    String? lastProviderName;

    while (true) {
      if (attempts.isEmpty && !localResolved) {
        localResolved = true;
        ProviderAttempt? local;
        try {
          local = await localFallback?.call();
        } catch (_) {
          local = null;
        }
        if (local != null) attempts.add(local);
      }
      if (attempts.isEmpty) break;
      final attempt = attempts.removeAt(0);
      var outputStarted = false;
      StreamErrorEvent? failure;
      try {
        await for (final event in attempt.provider.streamMessage(
          ChatRequest(
            messages: request.messages,
            model: attempt.model,
            params: attempt.params,
            tools: request.tools,
            cancelToken: request.cancelToken,
          ),
        )) {
          if (event case StreamErrorEvent()) {
            failure = event;
            break;
          }
          if (event is TextDeltaEvent || event is ToolCallsEvent) {
            outputStarted = true;
          }
          yield event;
        }
      } catch (_) {
        failure = const StreamErrorEvent(
          'The service connection ended unexpectedly.',
          kind: StreamErrorKind.server,
        );
      }

      if (failure == null) return;
      if (failure.kind == StreamErrorKind.cancelled ||
          (request.cancelToken?.isCancelled ?? false)) {
        yield const StreamDoneEvent();
        return;
      }
      if (outputStarted) {
        yield const StreamErrorEvent(
          'The response stopped unexpectedly. Try sending the message again.',
        );
        return;
      }

      _unavailable.add(attempt.provider.configId);
      lastFailure = failure;
      lastProviderName = attempt.provider.displayName;
      if (!attempt.isLocal) await _coolDown(attempt, failure);
    }

    if (lastFailure != null && lastProviderName != null) {
      yield StreamErrorEvent(
        providerFailureGuidance(lastProviderName, lastFailure),
        kind: lastFailure.kind,
        retryAfterSeconds: lastFailure.retryAfterSeconds,
      );
    } else {
      yield StreamErrorEvent(
        unavailableMessage ??
            'No ready AI service could answer. Check Providers or download a compatible on-device model.',
      );
    }
  }

  Future<void> _coolDown(
    ProviderAttempt attempt,
    StreamErrorEvent failure,
  ) async {
    final now = _now().toUtc();
    final seconds = switch (failure.kind) {
      StreamErrorKind.rateLimited => failure.retryAfterSeconds ?? 60,
      StreamErrorKind.dailyQuota => DateTime.utc(
        now.year,
        now.month,
        now.day + 1,
      ).difference(now).inSeconds,
      StreamErrorKind.timeout => 30,
      StreamErrorKind.server => 5,
      _ => 0,
    };
    if (seconds == 0) return;
    try {
      await writeCooldown(
        attempt.provider.configId,
        now.add(Duration(seconds: seconds)).millisecondsSinceEpoch ~/ 1000,
      );
    } catch (_) {
      // A persistence failure must not prevent the next provider attempt.
    }
  }
}

String providerCooldownGuidance(String providerName, int seconds) =>
    '$providerName is waiting after the service asked Nous to pause. Try again in ${_retryDuration(seconds)} or choose another model.';

String providerFailureGuidance(
  String providerName,
  StreamErrorEvent failure,
) => switch (failure.kind) {
  StreamErrorKind.cancelled => 'The request was cancelled.',
  StreamErrorKind.timeout =>
    '$providerName did not answer in time. Check your connection and try again.',
  StreamErrorKind.rateLimited =>
    '$providerName is rate limited${failure.retryAfterSeconds == null ? '' : ' for ${_retryDuration(failure.retryAfterSeconds!)}'}. Try again later or choose another model.',
  StreamErrorKind.dailyQuota =>
    '$providerName has reached its daily quota. Check credits or choose another model.',
  StreamErrorKind.server =>
    '$providerName is temporarily unavailable. Try again shortly.',
  StreamErrorKind.permanent =>
    '$providerName rejected the selected model or account access. Choose another model, or check credits and API permissions.',
};

String _retryDuration(int seconds) {
  if (seconds < 60) return '${seconds}s';
  if (seconds < 3600) return '${(seconds / 60).ceil()}m';
  return '${(seconds / 3600).ceil()}h';
}
