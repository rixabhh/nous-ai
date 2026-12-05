import 'package:flutter_test/flutter_test.dart';
import 'package:nous/core/models/chat_models.dart';
import 'package:nous/features/agent/data/agent_engine.dart';
import 'package:nous/features/agent/domain/agent_event.dart';
import 'package:nous/features/agent/domain/agent_tool.dart';
import 'package:nous/features/local_models/data/local_model_store.dart';
import 'package:nous/features/mcp/data/mcp_connection_manager.dart';
import 'package:nous/features/providers/domain/ai_provider.dart';
import 'package:nous/shared/widgets/confirm_action_sheet.dart';

void main() {
  const history = [
    ChatMessage(id: 'user-1', role: MessageRole.user, content: 'Run it'),
  ];
  const params = GenerationParams();

  AgentTool tool(ToolRisk risk, void Function() onRun) => AgentTool(
    name: 'test_tool',
    description: 'Test tool',
    inputSchema: const {'type': 'object'},
    risk: risk,
    run: (_) async {
      onRun();
      return 'ok';
    },
  );

  test('legacy or missing autonomous policy fails closed', () {
    expect(
      ConfirmationPolicyX.fromId(null),
      ConfirmationPolicy.destructiveOnly,
    );
    expect(
      ConfirmationPolicyX.fromId('autonomous'),
      ConfirmationPolicy.destructiveOnly,
    );
    expect(
      ConfirmationPolicyX.fromId('alwaysAsk'),
      ConfirmationPolicy.alwaysAsk,
    );
    expect(
      ConfirmationPolicyX.fromId('fullAccess'),
      ConfirmationPolicy.fullAccess,
    );
  });

  test('MCP tools are never classified as locally safe', () {
    expect(classifyMcpToolRisk('search', 'Read records'), ToolRisk.external);
    expect(classifyMcpToolRisk('add_item', null), ToolRisk.external);
    expect(
      classifyMcpToolRisk('delete_item', 'Delete a record'),
      ToolRisk.destructive,
    );
  });

  test('model state does not invent RAM before a profile is supplied', () {
    expect(const LocalModelState().totalDeviceRamGb, isNull);
  });

  test('agent loop is hard-capped at 15 reasoning steps', () async {
    var executions = 0;
    final provider = _ScriptedProvider(toolTurns: 100);
    final engine = AgentEngine(maxSteps: 100);

    await engine
        .run(
          provider: provider,
          history: history,
          model: 'test',
          params: params,
          tools: [tool(ToolRisk.safe, () => executions++)],
          policy: ConfirmationPolicy.destructiveOnly,
          requestConfirmation: (_, _) async => ConfirmResult.deny,
        )
        .toList();

    expect(engine.maxSteps, AgentEngine.maxAllowedSteps);
    expect(executions, AgentEngine.maxAllowedSteps);
    expect(provider.requests, AgentEngine.maxAllowedSteps + 1);
  });

  test('one provider turn cannot exceed the 15-action budget', () async {
    var executions = 0;
    final provider = _ScriptedProvider(toolTurns: 1, toolCallsPerTurn: 100);

    await AgentEngine()
        .run(
          provider: provider,
          history: history,
          model: 'test',
          params: params,
          tools: [tool(ToolRisk.safe, () => executions++)],
          policy: ConfirmationPolicy.destructiveOnly,
          requestConfirmation: (_, _) async => ConfirmResult.deny,
        )
        .toList();

    expect(executions, AgentEngine.maxAllowedActions);
    expect(provider.requests, 2);
  });

  test('risky tools require approval on every invocation', () async {
    var confirmations = 0;
    var executions = 0;
    final provider = _ScriptedProvider(toolTurns: 2);

    await AgentEngine()
        .run(
          provider: provider,
          history: history,
          model: 'test',
          params: params,
          tools: [tool(ToolRisk.external, () => executions++)],
          policy: ConfirmationPolicy.destructiveOnly,
          requestConfirmation: (_, _) async {
            confirmations++;
            return ConfirmResult.allow;
          },
        )
        .toList();

    expect(confirmations, 2);
    expect(executions, 2);
  });

  test('forced confirmation applies even to a safe tool', () async {
    var confirmations = 0;
    var executions = 0;

    await AgentEngine()
        .run(
          provider: _ScriptedProvider(toolTurns: 1),
          history: history,
          model: 'test',
          params: params,
          tools: [tool(ToolRisk.safe, () => executions++)],
          policy: ConfirmationPolicy.destructiveOnly,
          forceConfirm: const {'test_tool'},
          requestConfirmation: (_, _) async {
            confirmations++;
            return ConfirmResult.allow;
          },
        )
        .toList();

    expect(confirmations, 1);
    expect(executions, 1);
  });

  test('full access runs forced risky tools without confirmation', () async {
    var confirmations = 0;
    var executions = 0;

    await AgentEngine()
        .run(
          provider: _ScriptedProvider(toolTurns: 1),
          history: history,
          model: 'test',
          params: params,
          tools: [tool(ToolRisk.destructive, () => executions++)],
          policy: ConfirmationPolicy.fullAccess,
          forceConfirm: const {'test_tool'},
          requestConfirmation: (_, _) async {
            confirmations++;
            return ConfirmResult.deny;
          },
        )
        .toList();

    expect(confirmations, 0);
    expect(executions, 1);
  });

  test('denied tool is never executed', () async {
    var executions = 0;

    await AgentEngine()
        .run(
          provider: _ScriptedProvider(toolTurns: 1),
          history: history,
          model: 'test',
          params: params,
          tools: [tool(ToolRisk.destructive, () => executions++)],
          policy: ConfirmationPolicy.destructiveOnly,
          requestConfirmation: (_, _) async => ConfirmResult.deny,
        )
        .toList();

    expect(executions, 0);
  });

  test('empty action response never reports successful completion', () async {
    final events = await AgentEngine()
        .run(
          provider: _ScriptedProvider(toolTurns: 0, emptyFinal: true),
          history: history,
          model: 'test',
          params: params,
          tools: [tool(ToolRisk.safe, () {})],
          policy: ConfirmationPolicy.destructiveOnly,
          requestConfirmation: (_, _) async => ConfirmResult.deny,
        )
        .toList();

    final answer = events.whereType<AgentAssistantMessageEvent>().single;
    final error = events.whereType<AgentRunErrorEvent>().single;
    expect(answer.message.content, contains('No action was executed'));
    expect(error.message, answer.message.content);
  });
}

class _ScriptedProvider implements AIProvider {
  _ScriptedProvider({
    required this.toolTurns,
    this.toolCallsPerTurn = 1,
    this.emptyFinal = false,
  });

  final int toolTurns;
  final int toolCallsPerTurn;
  final bool emptyFinal;
  int requests = 0;

  @override
  String get configId => 'test';

  @override
  String get displayName => 'Test';

  @override
  bool get supportsTools => true;

  @override
  bool get supportsVision => false;

  @override
  Future<List<String>> listModels() async => const ['test'];

  @override
  Stream<ChatStreamEvent> streamMessage(ChatRequest request) async* {
    requests++;
    if (request.tools.isNotEmpty && requests <= toolTurns) {
      yield ToolCallsEvent([
        for (var i = 0; i < toolCallsPerTurn; i++)
          ToolCallInfo(
            id: 'call-$requests-$i',
            name: 'test_tool',
            argumentsJson: '{}',
          ),
      ]);
    } else {
      if (!emptyFinal) yield const TextDeltaEvent('done');
    }
    yield const StreamDoneEvent();
  }
}
