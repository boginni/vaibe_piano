import 'package:music_synth/music_synth.dart';
import 'package:pitch_detection/pitch_detection.dart';
import 'package:record/record.dart';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:get_it/get_it.dart';

import '../../domain/repositories/practice_view_repository.dart';
import '../../external/datasources/practice_view_datasource.dart';
import '../../external/datasources/audio_output_choice_datasource.dart';
import '../../external/repositories/practice_view_repository_impl.dart';
import '../../domain/repositories/song_place_repository.dart';
import '../../external/datasources/song_places_datasource.dart';
import '../../external/repositories/song_place_repository_impl.dart';
import '../../domain/repositories/fingering_repository.dart';
import '../../external/datasources/fingerings_datasource.dart';
import '../../external/repositories/fingering_repository_impl.dart';
import '../../external/datasources/sound_presets_datasource.dart';
import '../../external/repositories/sound_preset_repository_impl.dart';
import '../../domain/repositories/sound_preset_repository.dart';

import '../../external/dto/models/selection_formats/text_selection_format.dart';
import '../../external/datasources/clipboard_datasource.dart';
import '../../external/repositories/selection_export_repository_impl.dart';
import '../../domain/repositories/selection_export_repository.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/midi_shortcut_repository.dart';
import '../../domain/repositories/audio_output_repository.dart';
import '../../domain/repositories/metronome_repository.dart';
import '../../domain/repositories/microphone_input_repository.dart';
import '../../domain/repositories/midi_input_repository.dart';
import '../../domain/repositories/synth_repository.dart';
import '../../domain/repositories/play_along_repository.dart';
import '../../domain/repositories/song_repository.dart';
import '../../domain/repositories/sound_repository.dart';
import '../../external/datasources/microphone_datasource.dart';
import '../../external/datasources/pitch_settings_datasource.dart';
import '../../external/datasources/midi_datasource.dart';
import '../../external/datasources/soloud_engine_datasource.dart';
import '../../external/datasources/soloud_keys_datasource.dart';
import '../../external/datasources/soloud_percussion_datasource.dart';
import '../../external/datasources/midi_shortcuts_datasource.dart';
import '../../external/datasources/recent_songs_datasource.dart';
import '../../external/datasources/song_file_datasource.dart';
import '../../external/datasources/sound_font_file_datasource.dart';
import '../../external/datasources/soundfont_datasource.dart';
import '../../external/dto/models/song_formats/music_xml_song_format.dart';
import '../../external/dto/models/song_formats/sheet_json_song_format.dart';
import '../../external/repositories/midi_shortcut_repository_impl.dart';
import '../../external/repositories/audio_output_repository_impl.dart';
import '../../external/repositories/metronome_repository_impl.dart';
import '../../external/repositories/microphone_input_repository_impl.dart';
import '../../external/repositories/midi_input_repository_impl.dart';
import '../../external/repositories/synth_repository_impl.dart';
import '../../external/repositories/play_along_repository_impl.dart';
import '../../external/repositories/song_repository_impl.dart';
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
    i.registerLazySingleton(SoundFontDatasource.new);
    i.registerFactory(() => SoundFontFileDatasource(SharedPreferencesAsync()));

    i.registerFactory<KeySampler>(() => const SimpleKeySampler());

    // One sound selection in flight at a time, whoever asks.
    i.registerLazySingleton<SoundRepository>(
      () => SoundRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    // One set of held and sustained notes, so nothing is left ringing.
    i.registerLazySingleton<SynthRepository>(
      () => SynthRepositoryImpl(i.get()),
    );

    i.registerFactory<AudioOutputRepository>(
      () => AudioOutputRepositoryImpl(i.get(), i.get()),
    );

    // --

    i.registerFactory<MidiDatasource>(MidiDatasource.forThisPlatform);

    // One MIDI reader per process, so closing the app can let go of the
    // device (stop aseqdump on Linux, close it in WinMM on Windows and in
    // CoreMIDI on macOS).
    i.registerLazySingleton<MidiInputRepository>(
      () => MidiInputRepositoryImpl(i.get()),
    );

    // One microphone for the process, and the repository owns its listening.
    i.registerLazySingleton(() => MicrophoneDatasource(AudioRecorder()));
    i.registerLazySingleton<MicrophoneInputRepository>(
      () => MicrophoneInputRepositoryImpl(
        i.get(),
        const PitchDetector(),
        PitchSettingsDatasource(SharedPreferencesAsync()),
      ),
    );

    // --

    // One metronome clock, so closing the app can stop it.
    i.registerLazySingleton<MetronomeRepository>(
      () => MetronomeRepositoryImpl(i.get()),
    );

    // --

    i.registerFactory(() => const SongFileDatasource());
    i.registerFactory(() => RecentSongsDatasource(SharedPreferencesAsync()));
    i.registerFactory<SongRepository>(
      () => SongRepositoryImpl(i.get(), i.get(), const [
        MusicXmlSongFormat(),
        SheetJsonSongFormat(),
      ]),
    );

    i.registerFactory(() => MidiShortcutsDatasource(SharedPreferencesAsync()));
    i.registerFactory<MidiShortcutRepository>(
      () => MidiShortcutRepositoryImpl(i.get()),
    );

    i.registerFactory(() => PracticeViewDatasource(SharedPreferencesAsync()));
    i.registerFactory(
      () => AudioOutputChoiceDatasource(SharedPreferencesAsync()),
    );
    i.registerFactory<PracticeViewRepository>(
      () => PracticeViewRepositoryImpl(i.get()),
    );

    i.registerFactory(() => const ClipboardDatasource());
    i.registerFactory<SelectionExportRepository>(
      () => SelectionExportRepositoryImpl(i.get(), const [
        TextSelectionFormat(),
      ]),
    );

    i.registerFactory(() => SongPlacesDatasource(SharedPreferencesAsync()));
    i.registerFactory<SongPlaceRepository>(
      () => SongPlaceRepositoryImpl(i.get()),
    );

    i.registerFactory(() => FingeringsDatasource(SharedPreferencesAsync()));
    i.registerFactory<FingeringRepository>(
      () => FingeringRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory(() => SoundPresetsDatasource(SharedPreferencesAsync()));
    i.registerFactory<SoundPresetRepository>(
      () => SoundPresetRepositoryImpl(i.get()),
    );

    // One play-along per process: practice feeds it every note played.
    i.registerLazySingleton<PlayAlongRepository>(PlayAlongRepositoryImpl.new);
  }

  static T get<T extends Object>() => _app.get<T>();
}
