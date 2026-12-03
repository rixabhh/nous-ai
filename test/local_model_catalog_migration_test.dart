import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/local_models/data/local_model_info.dart';
import 'package:nous/features/local_models/data/local_model_store.dart';

void main() {
  test('replaces retired presets while preserving imported models', () {
    final saved = [
      _model('preset_deepseek_r1', 'retired.gguf'),
      _model('preset_qwen25_05b', 'old-name.gguf'),
      _model('imported-model', 'personal.gguf'),
    ];

    final reconciled = LocalModelStoreNotifier.reconcilePresets(saved);

    expect(reconciled.map((model) => model.id), contains('imported-model'));
    expect(
      reconciled.map((model) => model.id),
      isNot(contains('preset_deepseek_r1')),
    );
    expect(
      reconciled.where((model) => model.id.startsWith('preset_')).length,
      3,
    );
    expect(
      reconciled.singleWhere((model) => model.id == 'preset_qwen25_05b').name,
      'qwen2.5-0.5b-instruct-q4_k_m.gguf',
    );
  });
}

LocalModelInfo _model(String id, String name) => LocalModelInfo(
  id: id,
  name: name,
  filePath: 'X:/missing/$name',
  fileSizeBytes: 1,
  type: LocalModelType.chatGguf,
  quantization: 'Q4_K_M',
  importedAt: DateTime.utc(2026),
);
