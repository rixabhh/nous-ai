import '../../../core/models/chat_models.dart';
import 'provider_types.dart';

typedef ProviderCapabilityDefaults = ({
  bool supportsVision,
  bool supportsJsonSchema,
  int maxContextTokens,
});

abstract final class ProviderConfigPolicy {
  static const defaultMaxContextTokens = 32768;

  static ProviderCapabilityDefaults defaultsFor(ProviderType type) => (
    supportsVision:
        type == ProviderType.openai ||
        type == ProviderType.anthropic ||
        type == ProviderType.gemini,
    supportsJsonSchema:
        type == ProviderType.openai ||
        type == ProviderType.gemini ||
        type == ProviderType.groq,
    maxContextTokens: defaultMaxContextTokens,
  );

  static String normalizeBaseUrl(ProviderType type, String rawValue) {
    if (type == ProviderType.mock) return '';
    final value = rawValue.trim().isEmpty
        ? type.defaultBaseUrl
        : rawValue.trim();
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAuthority) {
      throw const FormatException('Enter a complete service URL.');
    }
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'https' && scheme != 'http') {
      throw const FormatException('Use an HTTP or HTTPS service URL.');
    }
    final allowsLocalHttp =
        type == ProviderType.ollama || type == ProviderType.custom;
    if (!allowsLocalHttp && scheme != 'https') {
      throw const FormatException('This service requires an HTTPS address.');
    }
    if (uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.contains('..')) {
      throw const FormatException(
        'Remove credentials, query text, and fragments from the service URL.',
      );
    }

    var path = uri.path;
    while (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return uri
        .replace(
          scheme: scheme,
          host: uri.host.toLowerCase(),
          path: path == '/' ? '' : path,
        )
        .toString();
  }

  static int normalizeContextLimit(int value) =>
      value.clamp(512, 2 * 1024 * 1024).toInt();

  static GenerationParams normalizeParams(
    GenerationParams params, {
    required int maxContextTokens,
  }) {
    final contextLimit = normalizeContextLimit(maxContextTokens);
    return GenerationParams(
      temperature: params.temperature.clamp(0, 2).toDouble(),
      topP: params.topP.clamp(0, 1).toDouble(),
      maxTokens: params.maxTokens.clamp(1, contextLimit).toInt(),
      frequencyPenalty: params.frequencyPenalty.clamp(-2, 2).toDouble(),
      presencePenalty: params.presencePenalty.clamp(-2, 2).toDouble(),
      systemPrompt: params.systemPrompt,
    );
  }
}
