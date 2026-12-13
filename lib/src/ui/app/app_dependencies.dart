import '../settings/controllers/settings_store.dart';
import '../sound/controllers/sound_store.dart';
import '../sound_presets/controllers/sound_presets_store.dart';

import 'package:flutter/services.dart';

import 'package:feature_auth/feature_auth.dart';
import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:media_file_picker/media_file_picker.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:music_synth/music_synth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pitch_detection/pitch_detection.dart';
import 'package:record/record.dart';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:get_it/get_it.dart';

import '../../domain/dto/entities/levels/level_entity.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/app_info_repository.dart';
import '../../domain/repositories/local_files_repository.dart';
import '../../external/datasources/app_info_datasource.dart';
import '../../external/datasources/file_manager_datasource.dart';
import '../../external/datasources/local_files_datasource.dart';
import '../../external/repositories/app_info_repository_impl.dart';
import '../../external/repositories/local_files_repository_impl.dart';
import '../../external/repositories/account_repository_impl.dart';
import '../../domain/repositories/level_repository.dart';
import '../../domain/repositories/score_attempt_repository.dart';
import '../../domain/repositories/sound_choice_repository.dart';
import '../../external/datasources/levels_datasource.dart';
import '../../external/datasources/score_attempts_datasource.dart';
import '../../external/datasources/sound_choice_datasource.dart';
import '../../external/repositories/level_repository_impl.dart';
import '../../external/repositories/score_attempt_repository_impl.dart';
import '../../external/repositories/sound_choice_repository_impl.dart';
import '../../domain/repositories/screen_view_repository.dart';
import '../../domain/repositories/session_export_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/sheet_writing_repository.dart';
import '../../external/datasources/session_export_datasource.dart';
import '../../external/datasources/screen_view_datasource.dart';
import '../../external/datasources/settings_datasource.dart';
import '../../external/datasources/audio_output_choice_datasource.dart';
import '../../external/repositories/screen_view_repository_impl.dart';
import '../../external/repositories/session_export_repository_impl.dart';
import '../../external/repositories/settings_repository_impl.dart';
import '../../external/repositories/sheet_writing_repository_impl.dart';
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

import 'package:metronome/metronome.dart';
import 'package:side_outputs/side_outputs.dart';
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
import '../../external/datasources/metronome_settings_datasource.dart';
import '../../external/datasources/soloud_percussion_datasource.dart';
import '../../external/datasources/soloud_routes_datasource.dart';
import '../../external/datasources/midi_shortcuts_datasource.dart';
import '../../external/datasources/recent_songs_datasource.dart';
import '../../external/datasources/preview_synth_datasource.dart';
import '../../external/datasources/song_file_datasource.dart';
import '../../external/datasources/sound_font_file_datasource.dart';
import '../../external/datasources/soundfont_datasource.dart';
import '../../external/dto/models/song_formats/music_xml_song_format.dart';
import '../../external/dto/models/song_formats/sheet_json_song_format.dart';
import '../../external/dto/models/song_formats/song_format.dart';
import '../../external/dto/models/song_formats/song_format_reader.dart';
import '../../external/repositories/midi_shortcut_repository_impl.dart';
import '../../external/repositories/audio_output_repository_impl.dart';
import '../../external/repositories/metronome_repository_impl.dart';
import '../../external/repositories/microphone_input_repository_impl.dart';
import '../../external/repositories/midi_input_repository_impl.dart';
import '../../external/repositories/synth_repository_impl.dart';
import '../../external/repositories/play_along_repository_impl.dart';
import '../../external/repositories/song_repository_impl.dart';
import '../../external/repositories/sound_repository_impl.dart';
import 'app_routes.dart';
import 'extensions/picker_texts_extensions.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static const _songFormats = <SongFormat>[
    MusicXmlSongFormat(),
    SheetJsonSongFormat(),
  ];

  static void init() {
    _init(_app);
  }

  static void _init(GetIt i) {
    i.registerLazySingleton(() => SoloudEngineDatasource(SoLoud.instance));
    // The outputs opened besides the engine's belong to the process.
    i.registerLazySingleton(() => SoloudRoutesDatasource(const SideOutputs()));
    i.registerLazySingleton(
      () => SoloudKeysDatasource(SoLoud.instance, i.get()),
    );
    i.registerLazySingleton(
      () => SoloudPercussionDatasource(SoLoud.instance, i.get()),
    );

    i.registerLazySingleton(AppRoutes.new);
    // The app's theme and language follow the settings, above every route.
    i.registerLazySingleton(SettingsStore.new);
    // The splash loads the sound, the shell plays it.
    i.registerLazySingleton(SoundStore.new);
    i.registerLazySingleton(SoundPresetsStore.new);

    i.registerLazySingleton<FilePicker>(
      () => CustomFilePicker(
        navigatorKey: i.get<AppRoutes>().navigatorKey,
        texts: (context) => context.filePickerTexts,
        plugins: [
          MediaFilePickerPlugin(
            player: i.get(),
            texts: (context) => context.mediaPreviewTexts,
          ),
        ],
      ),
    );

    i.registerLazySingleton(() => PreviewSynthDatasource(i.get()));
    i.registerLazySingleton(
      () => MediaPlayerController(
        store: MediaPlayerStore(),
        engines: [
          SynthMediaEngine(
            // Looked up when a song is played: the picker these datasources
            // need is the one this player is in.
            synth: () => i.get<PreviewSynthDatasource>().open(),
            player: SongPlayer(PcmPlayer(SoLoudAudioOutput(SoLoud.instance))),
            readers: [
              SongFormatReader(
                (path) => switch (LevelEntity.fileOf(path)) {
                  final file? => i.get<LevelsDatasource>().readFile(file),
                  null => i.get<SongFileDatasource>().read(path),
                },
                _songFormats,
              ),
            ],
          ),
        ],
      ),
    );

    i.registerFactory(() => const FileManagerDatasource());
    i.registerFactory(
      () => const LocalFilesDatasource(getApplicationSupportDirectory),
    );
    i.registerFactory(() => const SessionExportDatasource());
    i.registerFactory<LocalFilesRepository>(
      () => LocalFilesRepositoryImpl(i.get(), i.get(), i.get()),
    );
    i.registerFactory<AppInfoRepository>(
      () => const AppInfoRepositoryImpl(AppInfoDatasource()),
    );

    i.registerLazySingleton(SoundFontDatasource.new);
    i.registerFactory(
      () => SoundFontFileDatasource(
        SharedPreferencesAsync(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<KeySampler>(() => const SimpleKeySampler());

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

    i.registerLazySingleton<SynthRepository>(
      () => SynthRepositoryImpl(i.get()),
    );

    i.registerFactory<AudioOutputRepository>(
      () => AudioOutputRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<MidiDatasource>(MidiDatasource.forThisPlatform);

    i.registerLazySingleton<MidiInputRepository>(
      () => MidiInputRepositoryImpl(i.get()),
    );

    i.registerLazySingleton(() => MicrophoneDatasource(AudioRecorder()));
    i.registerLazySingleton<MicrophoneInputRepository>(
      () => MicrophoneInputRepositoryImpl(
        i.get(),
        const PitchDetector(),
        const MultiPitchDetector(),
        PitchSettingsDatasource(SharedPreferencesAsync()),
      ),
    );

    i.registerLazySingleton<MetronomeRepository>(
      () => MetronomeRepositoryImpl(
        i.get(),
        MetronomeSettingsDatasource(SharedPreferencesAsync()),
        Metronome(),
      ),
    );

    i.registerFactory(() => SongFileDatasource(i.get()));
    i.registerFactory(() => RecentSongsDatasource(SharedPreferencesAsync()));
    i.registerFactory<SongRepository>(
      () => SongRepositoryImpl(i.get(), i.get(), i.get(), _songFormats),
    );

    i.registerFactory(() => LevelsDatasource(rootBundle));
    i.registerFactory(() => ScoreAttemptsDatasource(SharedPreferencesAsync()));
    i.registerFactory<LevelRepository>(
      () => LevelRepositoryImpl(i.get(), i.get()),
    );
    i.registerFactory<ScoreAttemptRepository>(
      () => ScoreAttemptRepositoryImpl(i.get()),
    );

    i.registerFactory(() => SoundChoiceDatasource(SharedPreferencesAsync()));
    // A singleton: it holds the choice waiting to be saved.
    i.registerLazySingleton<SoundChoiceRepository>(
      () => SoundChoiceRepositoryImpl(i.get()),
    );

    i.registerFactory(() => MidiShortcutsDatasource(SharedPreferencesAsync()));
    i.registerFactory<MidiShortcutRepository>(
      () => MidiShortcutRepositoryImpl(i.get()),
    );

    i.registerFactory(() => ScreenViewDatasource(SharedPreferencesAsync()));
    i.registerFactory(
      () => AudioOutputChoiceDatasource(SharedPreferencesAsync()),
    );
    i.registerFactory<ScreenViewRepository>(
      () => ScreenViewRepositoryImpl(i.get()),
    );

    i.registerFactory(() => SettingsDatasource(SharedPreferencesAsync()));
    i.registerFactory<SettingsRepository>(
      () => SettingsRepositoryImpl(i.get()),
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

    i.registerLazySingleton<PlayAlongRepository>(PlayAlongRepositoryImpl.new);
    i.registerFactory<SheetWritingRepository>(
      () => const SheetWritingRepositoryImpl(),
    );
    i.registerFactory<SessionExportRepository>(
      () => SessionExportRepositoryImpl(i.get(), i.get()),
    );

    // --

    // The sandbox's emails and codes, shown on the page that waits for them.
    i.registerLazySingleton(
      () => SandboxInboxController(store: SandboxInboxStore()),
    );
    // A singleton: the session's stream and token refresh live in it.
    i.registerLazySingleton<AuthAdapter>(() => _sandboxAuth(i));
    i.registerFactory<AccountRepository>(() => AccountRepositoryImpl(i.get()));
  }

  // An offline auth server inside the app, until a real one exists. The
  // session is kept in memory, so the app always starts as a guest; the
  // accounts made are kept, to sign in to again.
  static AuthAdapter _sandboxAuth(GetIt i) => SandboxAuthAdapter.create(
    InMemoryAuthSessionStorage(),
    SandboxAuthBackend(
      SandboxAccountsDatasource(
        PreferencesAuthSessionStorage(
          SharedPreferencesAsync(),
          storageKey: 'sandbox_auth_accounts',
        ),
      ),
      onMessageSent: i.get<SandboxInboxController>().receive,
      responseDelay: const Duration(milliseconds: 500),
    ),
  );

  static T get<T extends Object>() => _app.get<T>();
}
