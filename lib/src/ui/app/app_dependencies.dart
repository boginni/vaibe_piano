import '../settings/controllers/settings_store.dart';
import '../sound/controllers/sound_store.dart';
import '../sound_presets/controllers/sound_presets_store.dart';

import 'package:app_assets/app_assets.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:feature_auth/feature_auth.dart';
import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:feature_open_with/feature_open_with.dart';
import 'package:media_file_picker/media_file_picker.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:music_synth/music_synth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:platform_io/platform_io.dart';
import 'package:pitch_detection/pitch_detection.dart';
import 'package:record/record.dart';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:get_it/get_it.dart';

import '../../domain/dto/entities/levels/level_entity.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/app_info_repository.dart';
import '../../domain/repositories/local_files_repository.dart';
import '../../domain/repositories/open_with_repository.dart';
import '../../domain/repositories/tray_repository.dart';
import '../../external/datasources/tray_datasource.dart';
import '../../external/repositories/tray_repository_impl.dart';
import '../../external/stores/tray_store.dart';
import '../../external/datasources/recommended_sound_fonts_datasource.dart';
import '../../external/datasources/browser_datasource.dart';
import '../../external/repositories/recommended_sound_fonts_repository_impl.dart';
import '../../external/repositories/browser_repository_impl.dart';
import '../../domain/repositories/recommended_sound_fonts_repository.dart';
import '../../domain/repositories/browser_repository.dart';
import '../../external/datasources/previewed_sound_font_datasource.dart';
import '../../external/repositories/sound_font_preview_repository_impl.dart';
import '../../external/stores/previewed_sound_font_store.dart';
import '../../domain/repositories/sound_font_preview_repository.dart';
import '../../external/repositories/open_with_repository_impl.dart';
import '../../external/stores/open_with_watch_store.dart';
import '../../external/datasources/app_info_datasource.dart';
import '../../external/datasources/file_manager_datasource.dart';
import '../../external/datasources/local_files_datasource.dart';
import '../../external/repositories/app_info_repository_impl.dart';
import '../../external/repositories/local_files_repository_impl.dart';
import '../../external/repositories/account_repository_impl.dart';
import '../../domain/repositories/level_repository.dart';
import '../../domain/repositories/score_attempt_repository.dart';
import '../../domain/repositories/sound_choice_repository.dart';
import '../../external/audio/microphone_note_listener.dart';
import '../../external/datasources/built_in_sound_presets_datasource.dart';
import '../../external/datasources/loaded_sounds_datasource.dart';
import '../../external/datasources/midi_device_scan_datasource.dart';
import '../../external/datasources/sound_defaults_datasource.dart';
import '../../external/stores/account_watch_store.dart';
import '../../external/stores/loaded_sounds_store.dart';
import '../../external/stores/metronome_settings_store.dart';
import '../../external/stores/microphone_listening_store.dart';
import '../../external/stores/midi_connection_store.dart';
import '../../external/stores/midi_device_scan_store.dart';
import '../../external/stores/open_sound_font_store.dart';
import '../../external/stores/play_along_progress_store.dart';
import '../../external/stores/sound_choice_save_store.dart';
import '../../external/stores/synth_channels_store.dart';
import '../../external/stores/preview_synth_store.dart';
import '../../external/stores/soloud_engine_store.dart';
import '../../external/stores/soloud_keys_store.dart';
import '../../external/stores/soloud_percussion_store.dart';
import '../../external/stores/soloud_routes_store.dart';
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
import '../../external/audio/percussion_synthesizer.dart';
import '../../external/datasources/soloud_percussion_datasource.dart';
import '../../external/datasources/soloud_routes_datasource.dart';
import '../../external/datasources/midi_shortcuts_datasource.dart';
import '../../external/datasources/recent_songs_datasource.dart';
import '../../external/datasources/preview_synth_datasource.dart';
import '../../external/datasources/song_file_datasource.dart';
import '../../external/datasources/sound_font_file_datasource.dart';
import '../../external/datasources/soundfont_datasource.dart';
import '../../external/dto/models/song_formats/midi_song_format.dart';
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
import '../auth/sandbox/sandbox_messages_controller.dart';
import '../auth/sandbox/sandbox_messages_store.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static const _songFormats = <SongFormat>[
    MusicXmlSongFormat(),
    MidiSongFormat(),
    SheetJsonSongFormat(),
  ];

  static void init() {
    _registerAll(_app);
  }

  /// Lazy singletons are what holds something for the whole process: the
  /// engine, its side outputs, the MIDI reader and the stores below.
  ///
  /// - `SettingsStore`: the theme and the language follow it, above every route.
  /// - `SoundStore`, `SoundPresetsStore`: filled by the splash, used by the shell.
  /// - `LoadedSoundsStore`: shared by the repository and what loads the sounds.
  /// - `MicrophoneListeningStore`: shared by the repository and the listener.
  /// - `SoundChoiceRepository`: holds the choice waiting to be saved.
  /// - `SandboxMessagesController`: the emails and codes of the offline server.
  /// - `AuthAdapter`: the session's stream and token refresh live in it.
  /// - `OpenWithRepository`: holds the subscription to the files sent to the
  ///   app while it runs.
  /// - `PreviewedSoundFontStore`: the SoundFont shown before it is added and
  ///   the sounds heard from it, shared by its repository and datasource.
  /// - `TrayRepository`: the tray icon and the window's close listener are
  ///   the process's, one of each.
  ///
  /// The previews' synth is looked up when a song is played: the file picker it
  /// needs is the one the previews' player is in.
  static void _registerAll(GetIt i) {
    i.registerLazySingleton(HostPlatformDatasource.forThisPlatform);
    i.registerLazySingleton(FileSystemDatasource.forThisPlatform);
    i.registerLazySingleton(ProcessDatasource.forThisPlatform);
    i.registerLazySingleton(BackgroundWorkDatasource.forThisPlatform);

    i.registerLazySingleton(
      () => SoloudEngineDatasource(SoLoud.instance, store: SoloudEngineStore()),
    );

    i.registerLazySingleton(
      () => SoloudRoutesDatasource(
        const SideOutputs(),
        engineVolume: i.get<SoloudEngineDatasource>().globalVolume,
        store: SoloudRoutesStore(),
      ),
    );

    i.registerLazySingleton(
      () => SoloudKeysDatasource(
        SoLoud.instance,
        i.get(),
        store: SoloudKeysStore(),
      ),
    );
    i.registerLazySingleton(
      () => SoloudPercussionDatasource(
        SoLoud.instance,
        i.get(),
        const PercussionSynthesizer(),
        store: SoloudPercussionStore(),
      ),
    );

    i.registerLazySingleton(AppRoutes.new);

    i.registerLazySingleton(SettingsStore.new);

    i.registerLazySingleton(SoundStore.new);
    i.registerLazySingleton(SoundPresetsStore.new);

    i.registerLazySingleton<FilePicker>(
      () => !i.get<HostPlatformDatasource>().platform.isDesktop
          ? const FileSelectorFilePicker()
          : CustomFilePicker(
              navigatorKey: i.get<AppRoutes>().navigatorKey,
              texts: (context) {
                return context.filePickerTexts;
              },
              plugins: [
                MediaFilePickerPlugin(
                  player: i.get(),
                  texts: (context) {
                    return context.mediaPreviewTexts;
                  },
                ),
              ],
            ),
    );

    i.registerLazySingleton(
      () => PreviewSynthDatasource(
        i.get(),
        i.get(),
        store: PreviewSynthStore(),
      ),
    );
    i.registerLazySingleton(
      () => MediaPlayerController(
        store: MediaPlayerStore(),
        engines: [
          SynthMediaEngine(
            synth: () => i.get<PreviewSynthDatasource>().open(),
            player: SongPlayer(PcmPlayer(SoLoudAudioOutput(SoLoud.instance))),
            readers: [
              SongFormatReader(
                (path) => switch (LevelEntity.fileOf(path)) {
                  final file? => i.get<LevelsDatasource>().readFile(file),
                  null => i.get<SongFileDatasource>().read(path),
                },
                _songFormats,
                i.get(),
              ),
            ],
          ),
        ],
      ),
    );

    i.registerFactory(() => FileManagerDatasource(i.get(), i.get(), i.get()));
    i.registerFactory(
      () => LocalFilesDatasource(
        () async => (await getApplicationSupportDirectory()).path,
        i.get(),
        i.get(),
      ),
    );
    i.registerFactory(
      () => SessionExportDatasource(
        i.get(),
        i.get(),
        () async => (await getApplicationDocumentsDirectory()).path,
      ),
    );
    i.registerFactory(
      () => RecommendedSoundFontsDatasource(
        http.Client(),
        rootBundle,
        readsLocalCopy: kDebugMode,
      ),
    );
    i.registerFactory<RecommendedSoundFontsRepository>(
      () => RecommendedSoundFontsRepositoryImpl(i.get()),
    );
    i.registerFactory(() => const BrowserDatasource());
    i.registerFactory<BrowserRepository>(() => BrowserRepositoryImpl(i.get()));
    i.registerFactory<LocalFilesRepository>(
      () => LocalFilesRepositoryImpl(i.get(), i.get(), i.get()),
    );
    i.registerLazySingleton<TrayRepository>(
      () => TrayRepositoryImpl(
        TrayDatasource.forThisPlatform(),
        i.get(),
        store: TrayStore(),
        iconAsset: AppAssetsImages.trayIconPng,
      ),
    );
    i.registerFactory<OpenWithReceiver>(
      () => const MethodChannelOpenWithReceiver(),
    );
    i.registerFactory<OpenWithRegistration>(
      () => ScriptOpenWithRegistration(
        host: i.get(),
        files: i.get(),
        processes: i.get(),
        assetsFolder: AppAssetsOpenWith.folder,
      ),
    );
    i.registerLazySingleton<OpenWithRepository>(
      () => OpenWithRepositoryImpl(
        i.get(),
        i.get(),
        store: OpenWithWatchStore(),
        registersWithSystem: kReleaseMode,
      ),
    );
    i.registerFactory<AppInfoRepository>(
      () => const AppInfoRepositoryImpl(AppInfoDatasource()),
    );

    i.registerLazySingleton(
      () => SoundFontDatasource(i.get(), store: OpenSoundFontStore()),
    );
    i.registerLazySingleton(PreviewedSoundFontStore.new);
    i.registerFactory(
      () => PreviewedSoundFontDatasource(i.get(), i.get(), store: i.get()),
    );
    i.registerLazySingleton<SoundFontPreviewRepository>(
      () => SoundFontPreviewRepositoryImpl(i.get(), i.get(), store: i.get()),
    );
    i.registerFactory(
      () => SoundFontFileDatasource(
        SharedPreferencesAsync(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<KeySampler>(() => const SimpleKeySampler());

    i.registerLazySingleton(LoadedSoundsStore.new);
    i.registerFactory(
      () => LoadedSoundsDatasource(i.get(), i.get(), i.get(), store: i.get()),
    );
    i.registerFactory(() => const SoundDefaultsDatasource());
    i.registerLazySingleton<SoundRepository>(
      () => SoundRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        store: i.get(),
      ),
    );

    i.registerLazySingleton<SynthRepository>(
      () => SynthRepositoryImpl(i.get(), store: SynthChannelsStore()),
    );

    i.registerFactory<AudioOutputRepository>(
      () => AudioOutputRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<MidiDatasource>(MidiDatasource.forThisPlatform);

    i.registerLazySingleton<MidiInputRepository>(
      () => MidiInputRepositoryImpl(
        i.get(),
        MidiDeviceScanDatasource(i.get(), store: MidiDeviceScanStore()),
        store: MidiConnectionStore(),
      ),
    );

    i.registerLazySingleton(() => MicrophoneDatasource(AudioRecorder()));

    i.registerLazySingleton(MicrophoneListeningStore.new);
    i.registerFactory(
      () => MicrophoneNoteListener(
        const PitchDetector(),
        const MultiPitchDetector(),
        store: i.get(),
        sampleRate: i.get<MicrophoneDatasource>().sampleRate,
      ),
    );
    i.registerLazySingleton<MicrophoneInputRepository>(
      () => MicrophoneInputRepositoryImpl(
        i.get(),
        i.get(),
        PitchSettingsDatasource(SharedPreferencesAsync()),
        store: i.get(),
      ),
    );

    i.registerLazySingleton<MetronomeRepository>(
      () => MetronomeRepositoryImpl(
        i.get(),
        MetronomeSettingsDatasource(SharedPreferencesAsync()),
        Metronome(),
        store: MetronomeSettingsStore(),
      ),
    );

    i.registerFactory(() => SongFileDatasource(i.get(), i.get()));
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

    i.registerLazySingleton<SoundChoiceRepository>(
      () => SoundChoiceRepositoryImpl(i.get(), store: SoundChoiceSaveStore()),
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
    i.registerFactory(() => const BuiltInSoundPresetsDatasource());
    i.registerFactory<SoundPresetRepository>(
      () => SoundPresetRepositoryImpl(i.get(), i.get()),
    );

    i.registerLazySingleton<PlayAlongRepository>(
      () => PlayAlongRepositoryImpl(store: PlayAlongProgressStore()),
    );
    i.registerFactory<SheetWritingRepository>(
      () => const SheetWritingRepositoryImpl(),
    );
    i.registerFactory<SessionExportRepository>(
      () => SessionExportRepositoryImpl(i.get(), i.get()),
    );

    i.registerLazySingleton(
      () => SandboxMessagesController(store: SandboxMessagesStore()),
    );

    i.registerFactory(
      () => const AuthDestinationSettings(requiresVerifiedEmail: true),
    );
    i.registerLazySingleton<AuthAdapter>(() => _sandboxAuth(i));
    i.registerFactory<AccountRepository>(
      () => AccountRepositoryImpl(i.get(), store: AccountWatchStore()),
    );
  }

  /// An offline auth server inside the app, until a real one exists. The
  /// session is kept in memory, so the app always starts as a guest; the
  /// accounts made are kept, to sign in to again.
  static AuthAdapter _sandboxAuth(GetIt i) => createSandboxAuthAdapter(
    InMemoryAuthSessionDatasource(),
    SandboxAuthDatasource(
      SandboxAccountsDatasource(
        PreferencesAuthSessionDatasource(
          SharedPreferencesAsync(),
          storageKey: 'sandbox_auth_accounts',
        ),
      ),
      store: SandboxAuthStore(),
      onMessageSent: i.get<SandboxMessagesController>().receive,
      responseDelay: const Duration(milliseconds: 500),
    ),
  );

  static T get<T extends Object>() => _app.get<T>();
}
