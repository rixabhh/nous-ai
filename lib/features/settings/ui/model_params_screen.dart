import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/storage/prefs_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';

class ModelParamsScreen extends ConsumerStatefulWidget {
  const ModelParamsScreen({super.key});

  @override
  ConsumerState<ModelParamsScreen> createState() => _ModelParamsScreenState();
}

class _ModelParamsScreenState extends ConsumerState<ModelParamsScreen> {
  double _temperature = 0.7;
  double _topP = 1;
  int _maxTokens = 4096;
  double _frequencyPenalty = 0;
  double _presencePenalty = 0;
  final _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    _temperature = prefs.getDouble('gen_temperature') ?? 0.7;
    _topP = prefs.getDouble('gen_top_p') ?? 1;
    _maxTokens = prefs.getInt('gen_max_tokens') ?? 4096;
    _frequencyPenalty = prefs.getDouble('gen_freq_penalty') ?? 0;
    _presencePenalty = prefs.getDouble('gen_presence_penalty') ?? 0;
    _instructionsController.text = prefs.getString('gen_system_prompt') ?? '';
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble('gen_temperature', _temperature);
    await prefs.setDouble('gen_top_p', _topP);
    await prefs.setInt('gen_max_tokens', _maxTokens);
    await prefs.setDouble('gen_freq_penalty', _frequencyPenalty);
    await prefs.setDouble('gen_presence_penalty', _presencePenalty);
    await prefs.setString(
      'gen_system_prompt',
      _instructionsController.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Model controls saved.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsPage(
      title: 'Model controls',
      description:
          'Defaults for new responses. Most people can leave these unchanged.',
      children: [
        AppSection(
          title: 'Response style',
          child: AppSurface(
            child: _ControlSlider(
              title: 'Precise to creative',
              valueLabel: _temperature.toStringAsFixed(2),
              description:
                  'Lower values stay predictable; higher values explore more varied answers.',
              value: _temperature,
              min: 0,
              max: 2,
              divisions: 40,
              onChanged: (value) => setState(() => _temperature = value),
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Response length',
          child: AppSurface(
            child: _ControlSlider(
              title: 'Maximum output',
              valueLabel: '$_maxTokens tokens',
              description:
                  'A ceiling for one response. The service may stop earlier.',
              value: _maxTokens.toDouble(),
              min: 256,
              max: 16384,
              divisions: 63,
              onChanged: (value) => setState(() => _maxTokens = value.toInt()),
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Advanced sampling',
          child: AppSurface(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(
                horizontal: AstryxTokens.space4,
                vertical: AstryxTokens.space1,
              ),
              title: const Text('Show technical controls'),
              subtitle: const Text('Sampling, repetition, and global prompt'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                _ControlSlider(
                  title: 'Top P',
                  valueLabel: _topP.toStringAsFixed(2),
                  description: 'Limits the pool of likely next words.',
                  value: _topP,
                  min: 0,
                  max: 1,
                  divisions: 20,
                  onChanged: (value) => setState(() => _topP = value),
                ),
                _ControlSlider(
                  title: 'Frequency penalty',
                  valueLabel: _frequencyPenalty.toStringAsFixed(2),
                  description: 'Discourages repeating the same wording.',
                  value: _frequencyPenalty,
                  min: -2,
                  max: 2,
                  divisions: 40,
                  onChanged: (value) =>
                      setState(() => _frequencyPenalty = value),
                ),
                _ControlSlider(
                  title: 'Presence penalty',
                  valueLabel: _presencePenalty.toStringAsFixed(2),
                  description: 'Encourages introducing new topics.',
                  value: _presencePenalty,
                  min: -2,
                  max: 2,
                  divisions: 40,
                  onChanged: (value) =>
                      setState(() => _presencePenalty = value),
                ),
                TextField(
                  controller: _instructionsController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Global instructions (optional)',
                    hintText: 'Instructions applied to every new response',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space6),
        AppButton(label: 'Save controls', expanded: true, onPressed: _save),
      ],
    );
  }
}

class _ControlSlider extends StatelessWidget {
  const _ControlSlider({
    required this.title,
    required this.valueLabel,
    required this.description,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final String valueLabel;
  final String description;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(valueLabel, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: AstryxTokens.space1),
        Text(
          description,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.astryx.textSecondary),
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
