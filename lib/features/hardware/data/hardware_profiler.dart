import 'package:flutter/services.dart';

import '../domain/hardware_profile.dart';

class HardwareProfiler {
  const HardwareProfiler({
    this.channel = const MethodChannel('com.nous.agent/hardware'),
  });

  final MethodChannel channel;

  Future<HardwareProfile> snapshot() async {
    final raw = await channel.invokeMapMethod<Object?, Object?>('snapshot');
    if (raw == null) {
      throw const FormatException('Hardware profile is empty');
    }
    return HardwareProfile.fromMap(raw);
  }
}
