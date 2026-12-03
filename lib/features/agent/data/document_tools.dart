import 'package:nous/features/agent/domain/agent_tool.dart';

/// Pure document transformations that do not access device storage.
class DocumentAgentTools {
  const DocumentAgentTools._();

  static List<AgentTool> all() => [formatMarkdownDocument()];

  static AgentTool formatMarkdownDocument() => AgentTool(
    name: 'format_markdown_document',
    description:
        'Formats raw text or structured notes into GitHub Flavored Markdown.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'title': {'type': 'string', 'description': 'Document title header.'},
        'body': {'type': 'string', 'description': 'Main document content.'},
      },
      'required': ['title', 'body'],
    },
    risk: ToolRisk.safe,
    run: (args) async {
      final title = args['title'] as String? ?? 'Document';
      final body = args['body'] as String? ?? '';
      return '# $title\n\n$body\n\n---\n*Formatted by Nous Document Agent*';
    },
  );
}
