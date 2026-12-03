import 'package:flutter/services.dart';
import 'package:nous/features/agent/domain/agent_tool.dart';
import 'package:nous/features/hardware/data/hardware_profiler.dart';

/// Built-in Device Hardware & System Tools (Clipboard, Device Specs, System Info).
class DeviceAgentTools {
  const DeviceAgentTools._();

  static List<AgentTool> all() => [
    getClipboard(),
    setClipboard(),
    getDeviceInfo(),
  ];

  static AgentTool getClipboard() => AgentTool(
    name: 'get_clipboard',
    description:
        'Returns the current text content copied to the device clipboard.',
    inputSchema: const {'type': 'object', 'properties': <String, dynamic>{}},
    risk: ToolRisk.external,
    run: (args) async {
      try {
        final data = await Clipboard.getData(Clipboard.kTextPlain);
        final text = data?.text ?? '';
        if (text.isEmpty) return 'Clipboard is currently empty.';
        return 'Clipboard text: "$text"';
      } catch (e) {
        return 'Could not read clipboard: ${e.toString()}';
      }
    },
  );

  static AgentTool setClipboard() => AgentTool(
    name: 'set_clipboard',
    description: 'Copies a given text string to the device system clipboard.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'text': {
          'type': 'string',
          'description': 'The text string to copy to the clipboard.',
        },
      },
      'required': ['text'],
    },
    risk: ToolRisk.external,
    run: (args) async {
      final text = args['text'] as String? ?? '';
      if (text.isEmpty) return 'Error: Text cannot be empty.';
      try {
        await Clipboard.setData(ClipboardData(text: text));
        return 'Successfully copied text to system clipboard ("$text").';
      } catch (e) {
        return 'Failed to set clipboard: ${e.toString()}';
      }
    },
  );

  static AgentTool getDeviceInfo({
    HardwareProfiler profiler = const HardwareProfiler(),
  }) => AgentTool(
    name: 'get_device_info',
    description:
        'Returns hardware and OS system specifications of the mobile device.',
    inputSchema: const {'type': 'object', 'properties': <String, dynamic>{}},
    risk: ToolRisk.safe,
    run: (args) async {
      try {
        final profile = await profiler.snapshot();
        final ramGb = profile.memory.totalBytes / (1024 * 1024 * 1024);
        final freeRamGb = profile.memory.availableBytes / (1024 * 1024 * 1024);
        final freeStorageGb =
            profile.storage.availableBytes / (1024 * 1024 * 1024);
        return 'Device specifications:\n'
            '• Android API: ${profile.androidSdkInt}\n'
            '• Device: ${profile.manufacturer} ${profile.model}\n'
            '• Memory: ${freeRamGb.toStringAsFixed(1)} GB available of ${ramGb.toStringAsFixed(1)} GB\n'
            '• Storage available: ${freeStorageGb.toStringAsFixed(1)} GB\n'
            '• CPU cores: ${profile.cpu.logicalCoreCount}\n'
            '• Thermal status: ${profile.thermalStatus.name}';
      } on Object {
        return 'Device specifications are unavailable right now.';
      }
    },
  );
}
