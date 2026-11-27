import 'package:dio/dio.dart';
import 'package:nous/features/agent/domain/agent_tool.dart';
import 'package:nous/features/local_models/data/local_model_engine.dart';

/// Extra agent tools that may use network-backed services.
class ExtraAgentTools {
  const ExtraAgentTools._();

  static List<AgentTool> all() => [webSearch(), generateImage()];

  static AgentTool webSearch() => AgentTool(
    name: 'web_search',
    description:
        'Searches the web for up-to-date live information, news, weather, and facts.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description': 'Search query string (e.g. "latest tech news").',
        },
      },
      'required': ['query'],
    },
    risk: ToolRisk.external,
    run: (args) async {
      final query = args['query'] as String? ?? '';
      if (query.trim().isEmpty) return 'Error: Query cannot be empty.';

      try {
        final dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 8),
          ),
        );

        // 1. Try DuckDuckGo HTML search for live snippets & news
        final response = await dio.get(
          'https://html.duckduckgo.com/html/',
          queryParameters: {'q': query},
          options: Options(
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
            },
          ),
        );

        final html = response.data.toString();
        final matches = RegExp(
          r'<a class="result__snippet[^>]*>(.*?)<\/a>',
          dotAll: true,
        ).allMatches(html);

        final buffer = StringBuffer();
        buffer.writeln('Live web search results for "$query":\n');
        int count = 0;
        for (final m in matches) {
          final snippet = m
              .group(1)
              ?.replaceAll(RegExp(r'<[^>]*>'), '')
              .replaceAll('&quot;', '"')
              .replaceAll('&amp;', '&')
              .trim();
          if (snippet != null && snippet.isNotEmpty) {
            count++;
            buffer.writeln('$count. $snippet\n');
            if (count >= 5) break;
          }
        }

        if (count > 0) return buffer.toString().trim();

        // 2. Fallback: DuckDuckGo Instant Answer API
        final apiResp = await dio.get(
          'https://api.duckduckgo.com/',
          queryParameters: {'q': query, 'format': 'json', 'no_html': '1'},
        );

        if (apiResp.data is Map<String, dynamic>) {
          final abstractText = apiResp.data['AbstractText'] as String? ?? '';
          if (abstractText.isNotEmpty) {
            return 'Web search result for "$query":\n$abstractText';
          }
        }

        return 'Web search completed for "$query".';
      } catch (e) {
        return 'Web search failed for "$query": ${e.toString()}';
      }
    },
  );

  static AgentTool generateImage() => AgentTool(
    name: 'generate_image',
    description:
        'Generates high-quality 1:1 square AI artwork using a network service; the prompt may be sent to the third-party Pollinations endpoint. '
        'Always call this tool whenever the user asks to generate, create, draw, paint, design, visualize, or render an image, artwork, illustration, photo, or wallpaper. All images are generated in square 1:1 format.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'prompt': {
          'type': 'string',
          'description':
              'A descriptive visual prompt describing the scene, style, subject, lighting, and details for the image generation engine (e.g. "A fluffy ginger cat sleeping in a sunlit garden, photorealistic, 8k").',
        },
      },
      'required': ['prompt'],
    },
    risk: ToolRisk.external,
    run: (args) async {
      final prompt = (args['prompt'] as String? ?? '').trim();
      if (prompt.isEmpty) return 'Error: Image prompt cannot be empty.';

      try {
        // Always synthesize in strict 1:1 square ratio
        final file = await LocalAIProvider.synthesizeImageDirect(
          prompt: prompt,
          aspectRatio: '1:1',
        );
        return 'Image successfully generated and rendered directly in chat.\n![Generated Image](file://${file.path})';
      } catch (e) {
        return 'Failed to generate image: $e';
      }
    },
  );
}
