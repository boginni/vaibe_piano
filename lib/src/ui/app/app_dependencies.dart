import 'package:app_assets/app_assets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:get_it/get_it.dart';

import '../../domain/repositories/audio_output_repository.dart';
import '../../domain/repositories/metronome_repository.dart';
import '../../domain/repositories/midi_input_repository.dart';
import '../../domain/repositories/piano_repository.dart';
import '../../domain/repositories/sound_repository.dart';
import '../../external/datasources/alsa_midi_datasource.dart';
import '../../external/datasources/soloud_engine_datasource.dart';
import '../../external/datasources/soloud_keys_datasource.dart';
import '../../external/datasources/soloud_percussion_datasource.dart';
import '../../external/datasources/soundfont_datasource.dart';
import '../../external/datasources/synth_piano_datasource.dart';
import '../../external/repositories/audio_output_repository_impl.dart';
import '../../external/repositories/metronome_repository_impl.dart';
import '../../external/repositories/midi_input_repository_impl.dart';
import '../../external/repositories/piano_repository_impl.dart';
import '../../external/repositories/sound_repository_impl.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _init(_app);
  }

  static void _init(GetIt i) {
    // One audio engine per process: these hold its output, the keys' voices
    // and bus, and the metronome's samples.
    i.registerLazySingleton(() => SoloudEngineDatasource(SoLoud.instance));
    i.registerLazySingleton(() => SoloudKeysDatasource(SoLoud.instance));
    i.registerLazySingleton(() => SoloudPercussionDatasource(SoLoud.instance));

    // Parsing the SoundFont takes seconds; one worker keeps it parsed.
    i.registerLazySingleton(
      () => SoundFontDatasource(
        rootBundle,
        soundFontKey: AppAssetsResources.fluidR3GmSf2,
      ),
    );

    i.registerFactory(() => const SynthPianoDatasource());

    // One instrument selection in flight at a time, whoever asks.
    i.registerLazySingleton<SoundRepository>(
      () => SoundRepositoryImpl(i.get(), i.get(), i.get(), i.get(), i.get()),
    );

    // One set of held and sustained notes, so nothing is left ringing.
    i.registerLazySingleton<PianoRepository>(
      () => PianoRepositoryImpl(i.get()),
    );

    i.registerFactory<AudioOutputRepository>(
      () => AudioOutputRepositoryImpl(i.get()),
    );

    // --

    i.registerFactory(() => const AlsaMidiDatasource());

    // One MIDI reader per process, so closing the app can stop aseqdump.
    i.registerLazySingleton<MidiInputRepository>(
      () => MidiInputRepositoryImpl(i.get()),
    );

    // --

    // One metronome clock, so closing the app can stop it.
    i.registerLazySingleton<MetronomeRepository>(
      () => MetronomeRepositoryImpl(i.get()),
    );
  }

  static T get<T extends Object>() => _app.get<T>();
}
