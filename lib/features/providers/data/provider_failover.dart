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
    DateTime Function()? now,
  }) : _attempts = List.unmodifiable(attempts),
       _now = now ?? DateTime.now;

  final List<ProviderAttempt> _attempts;
  final ProviderCooldownWriter writeCooldown;
  final LocalProviderFallback? localFallback;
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
      if (!attempt.isLocal) await _coolDown(attempt, failure);
    }

    yield const StreamErrorEvent(
      'No ready AI service could answer. Check Providers or download a compatible on-device model.',
    );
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
