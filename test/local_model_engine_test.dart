import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nous/core/models/chat_models.dart';
import 'package:nous/features/local_models/data/local_model_engine.dart';
import 'package:nous/features/local_models/data/local_model_info.dart';
import 'package:nous/features/providers/domain/ai_provider.dart';

void main() {
  test('local provider never bypasses the validated load boundary', () async {
    final directory = await Directory.systemTemp.createTemp('nous-local-model');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/qwen.gguf')..writeAsBytesSync([1]);
    final engine = _FakeEngine();
    final provider = LocalAIProvider(
      activeModel: LocalModelInfo(
        id: 'model',
        name: 'qwen.gguf',
        filePath: file.path,
        fileSizeBytes: 1,
        type: LocalModelType.chatGguf,
        quantization: 'Q4_K_M',
        importedAt: DateTime.utc(2026),
      ),
      engine: engine,
    );

    final events = await provider
        .streamMessage(
          const ChatRequest(
            messages: [
              ChatMessage(
                id: 'message',
                role: MessageRole.user,
                content: 'Hello',
              ),
            ],
            model: 'qwen.gguf',
            params: GenerationParams(maxTokens: 512),
          ),
        )
        .toList();

    expect(events, hasLength(1));
    expect(events.single, isA<StreamErrorEvent>());
    expect(engine.loadCalls, 0);
  });
}

class _FakeEngine implements LocalInferenceEngine {
  int loadCalls = 0;

  @override
  String? get loadedModelPath => null;

  @override
  Future<bool> loadModel(LocalModelInfo model) async {
    loadCalls++;
    return true;
  }

  @override
  Future<void> clearContext() async {}

  @override
  Future<void> unload() async {}

  @override
  Future<void> stop() async {}

  @override
  Stream<String> generateStream(
    String prompt, {
    int maxTokens = 512,
    double temperature = 0.7,
    double topP = 0.9,
    int topK = 40,
    double repeatPenalty = 1.1,
  }) => const Stream.empty();
}
