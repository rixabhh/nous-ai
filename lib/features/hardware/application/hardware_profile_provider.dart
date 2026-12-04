import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hardware_profiler.dart';
import '../domain/hardware_profile.dart';

final hardwareProfilerProvider = Provider<HardwareProfiler>(
  (ref) => const HardwareProfiler(),
);

final hardwareProfileProvider = FutureProvider<HardwareProfile>(
  (ref) => ref.watch(hardwareProfilerProvider).snapshot(),
);
