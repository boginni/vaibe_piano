import 'package:platform_io/platform_io.dart';

import 'alsa_midi_datasource.dart';
import 'runner_midi_datasource.dart';
import 'midi_datasource.dart';
import 'no_midi_datasource.dart';
import 'win_mm_midi_datasource.dart';

MidiDatasource midiDatasource() =>
    switch (HostPlatformDatasource.forThisPlatform().platform) {
      HostPlatformEnum.windows => WinMmMidiDatasource(),
      HostPlatformEnum.macos ||
      HostPlatformEnum.ios ||
      HostPlatformEnum.android => const RunnerMidiDatasource(),
      HostPlatformEnum.linux => AlsaMidiDatasource(
        ProcessDatasource.forThisPlatform(),
      ),
      _ => const NoMidiDatasource(),
    };
