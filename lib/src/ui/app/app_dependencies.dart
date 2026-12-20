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
import '../../domain/factories/play_along_notes_factory.dart';
import '../../domain/factories/primary_pitch_factory.dart';
import '../../domain/factories/sheet_writing_factory.dart';
import '../../external/datasources/session_export_datasource.dart';
import '../../external/datasources/screen_view_datasource.dart';
import '../../external/datasources/settings_datasource.dart';
import '../../external/datasources/audio_output_choice_datasource.dart';
import '../../external/repositories/screen_view_repository_impl.dart';
import '../../external/repositories/session_export_repository_impl.dart';
import '../../external/repositories/settings_repository_impl.dart';
import '../../external/factories/play_along_notes_factory_impl.dart';
import '../../external/factories/primary_pitch_factory_impl.dart';
import '../../external/factories/sheet_writing_factory_impl.dart';
import '../../domain/repositories/song_place_repository.dart';
import '../../external/datasources/song_places_datasource.dart';
import '../../external/repositories/song_place_repository_impl.dart';
import '../../domain/repositories/file_manager_repository.dart';
import '../../domain/repositories/fingering_repository.dart';
import '../../external/datasources/fingerings_datasource.dart';
import '../../external/repositories/file_manager_repository_impl.dart';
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

  /// Registers the datasources and repositories in [locator].
  ///
  /// Lazy singletons hold what lives as long as the process: the engine, its
  /// side outputs, the MIDI reader, and these:
  /// - [SettingsStore]: the theme and the language follow it, above every route.
  /// - [SoundStore], [SoundPresetsStore]: filled by the splash, used by the shell.
  /// - [LoadedSoundsStore]: shared by the repository and what loads the sounds.
  /// - [MicrophoneListeningStore]: shared by the repository and the listener.
  /// - [SoundChoiceRepository]: holds the choice waiting to be saved.
  /// - [SandboxMessagesController]: the emails and codes of the offline server.
  /// - [AuthAdapter]: the session's stream and token refresh live in it.
  /// - [OpenWithRepository]: holds the subscription to the files sent while it runs.
  /// - [PreviewedSoundFontStore]: the SoundFont shown before it is added.
  /// - [TrayRepository]: the tray icon and the window's close listener.
  ///
  /// [PreviewSynthDatasource] is looked up when a song is played: the file picker
  /// it needs is the one the previews' player is in.
  static void _registerAll(GetIt locator) {
    locator.registerLazySingleton(HostPlatformDatasource.forThisPlatform);
    locator.registerLazySingleton(FileSystemDatasource.forThisPlatform);
    locator.registerLazySingleton(ProcessDatasource.forThisPlatform);
    locator.registerLazySingleton(BackgroundWorkDatasource.forThisPlatform);

    locator.registerLazySingleton(
      () => SoloudEngineDatasource(SoLoud.instance, store: SoloudEngineStore()),
    );

    locator.registerLazySingleton(
      () => SoloudRoutesDatasource(
        const SideOutputs(),
        engineVolume: locator.get<SoloudEngineDatasource>().globalVolume,
        store: SoloudRoutesStore(),
      ),
    );

    locator.registerLazySingleton(
      () => SoloudKeysDatasource(
        SoLoud.instance,
        locator.get(),
        store: SoloudKeysStore(),
      ),
    );
    locator.registerLazySingleton(
      () => SoloudPercussionDatasource(
        SoLoud.instance,
        locator.get(),
        const PercussionSynthesizer(),
        store: SoloudPercussionStore(),
      ),
    );

    locator.registerLazySingleton(AppRoutes.new);

    locator.registerLazySingleton(SettingsStore.new);

    locator.registerLazySingleton(SoundStore.new);
    locator.registerLazySingleton(SoundPresetsStore.new);

    locator.registerLazySingleton<FilePicker>(
      () => !locator.get<HostPlatformDatasource>().platform.isDesktop
          ? const FileSelectorFilePicker()
          : CustomFilePicker(
              navigatorKey: locator.get<AppRoutes>().navigatorKey,
              texts: (context) {
                return context.filePickerTexts;
              },
              plugins: [
                MediaFilePickerPlugin(
                  player: locator.get(),
                  texts: (context) {
                    return context.mediaPreviewTexts;
                  },
                ),
              ],
            ),
    );

    locator.registerLazySingleton(
      () => PreviewSynthDatasource(
        locator.get(),
        locator.get(),
        store: PreviewSynthStore(),
      ),
    );
    locator.registerLazySingleton(
      () => MediaPlayerController(
        store: MediaPlayerStore(),
        engines: [
          SynthMediaEngine(
            synth: () => locator.get<PreviewSynthDatasource>().open(),
            player: SongPlayer(PcmPlayer(SoLoudAudioOutput(SoLoud.instance))),
            readers: [
              SongFormatReader(
                (path) => switch (LevelEntity.fileOf(path)) {
                  final file? => locator.get<LevelsDatasource>().readFile(file),
                  null => locator.get<SongFileDatasource>().read(path),
                },
                _songFormats,
                locator.get(),
              ),
            ],
          ),
        ],
      ),
    );

    locator.registerFactory(
      () => FileManagerDatasource(locator.get(), locator.get(), locator.get()),
    );
    locator.registerFactory(
      () => LocalFilesDatasource(
        () async => (await getApplicationSupportDirectory()).path,
        locator.get(),
        locator.get(),
      ),
    );
    locator.registerFactory(
      () => SessionExportDatasource(
        locator.get(),
        locator.get(),
        () async => (await getApplicationDocumentsDirectory()).path,
      ),
    );
    locator.registerFactory(
      () => RecommendedSoundFontsDatasource(
        http.Client(),
        rootBundle,
        readsLocalCopy: kDebugMode,
      ),
    );
    locator.registerFactory<RecommendedSoundFontsRepository>(
      () => RecommendedSoundFontsRepositoryImpl(locator.get()),
    );
    locator.registerFactory(() => const BrowserDatasource());
    locator.registerFactory<BrowserRepository>(
      () => BrowserRepositoryImpl(locator.get()),
    );
    locator.registerFactory<LocalFilesRepository>(
      () =>
          LocalFilesRepositoryImpl(locator.get(), locator.get(), locator.get()),
    );
    locator.registerLazySingleton<TrayRepository>(
      () => TrayRepositoryImpl(
        TrayDatasource.forThisPlatform(),
        locator.get(),
        store: TrayStore(),
        iconAsset: AppAssetsImages.trayIconPng,
      ),
    );
    locator.registerFactory<OpenWithReceiver>(
      () => const MethodChannelOpenWithReceiver(),
    );
    locator.registerFactory<OpenWithRegistration>(
      () => ScriptOpenWithRegistration(
        host: locator.get(),
        files: locator.get(),
        processes: locator.get(),
        assetsFolder: AppAssetsOpenWith.folder,
      ),
    );
    locator.registerLazySingleton<OpenWithRepository>(
      () => OpenWithRepositoryImpl(
        locator.get(),
        locator.get(),
        registersWithSystem: kReleaseMode,
      ),
    );
    locator.registerFactory<AppInfoRepository>(
      () => const AppInfoRepositoryImpl(AppInfoDatasource()),
    );

    locator.registerLazySingleton(
      () => SoundFontDatasource(locator.get(), store: OpenSoundFontStore()),
    );
    locator.registerLazySingleton(PreviewedSoundFontStore.new);
    locator.registerFactory(
      () => PreviewedSoundFontDatasource(
        locator.get(),
        locator.get(),
        store: locator.get(),
      ),
    );
    locator.registerLazySingleton<SoundFontPreviewRepository>(
      () => SoundFontPreviewRepositoryImpl(
        locator.get(),
        locator.get(),
        store: locator.get(),
      ),
    );
    locator.registerFactory(
      () => SoundFontFileDatasource(
        SharedPreferencesAsync(),
        locator.get(),
        locator.get(),
        locator.get(),
      ),
    );

    locator.registerFactory<KeySampler>(() => const SimpleKeySampler());

    locator.registerLazySingleton(LoadedSoundsStore.new);
    locator.registerFactory(
      () => LoadedSoundsDatasource(
        locator.get(),
        locator.get(),
        locator.get(),
        store: locator.get(),
      ),
    );
    locator.registerFactory(() => const SoundDefaultsDatasource());
    locator.registerLazySingleton<SoundRepository>(
      () => SoundRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        store: locator.get(),
      ),
    );

    locator.registerLazySingleton<SynthRepository>(
      () => SynthRepositoryImpl(locator.get(), store: SynthChannelsStore()),
    );

    locator.registerFactory<AudioOutputRepository>(
      () => AudioOutputRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
      ),
    );

    locator.registerFactory<MidiDatasource>(MidiDatasource.forThisPlatform);

    locator.registerLazySingleton<MidiInputRepository>(
      () => MidiInputRepositoryImpl(
        locator.get(),
        MidiDeviceScanDatasource(locator.get(), store: MidiDeviceScanStore()),
        store: MidiConnectionStore(),
      ),
    );

    locator.registerLazySingleton(() => MicrophoneDatasource(AudioRecorder()));

    locator.registerLazySingleton(MicrophoneListeningStore.new);
    locator.registerFactory(
      () => MicrophoneNoteListener(
        const PitchDetector(),
        const MultiPitchDetector(),
        store: locator.get(),
        sampleRate: locator.get<MicrophoneDatasource>().sampleRate,
      ),
    );
    locator.registerLazySingleton<MicrophoneInputRepository>(
      () => MicrophoneInputRepositoryImpl(
        locator.get(),
        locator.get(),
        PitchSettingsDatasource(SharedPreferencesAsync()),
        store: locator.get(),
      ),
    );

    locator.registerLazySingleton<MetronomeRepository>(
      () => MetronomeRepositoryImpl(
        locator.get(),
        MetronomeSettingsDatasource(SharedPreferencesAsync()),
        Metronome(),
        store: MetronomeSettingsStore(),
      ),
    );

    locator.registerFactory(
      () => SongFileDatasource(locator.get(), locator.get()),
    );
    locator.registerFactory(
      () => RecentSongsDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory<SongRepository>(
      () => SongRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
        _songFormats,
      ),
    );

    locator.registerFactory(() => LevelsDatasource(rootBundle));
    locator.registerFactory(
      () => ScoreAttemptsDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory<LevelRepository>(
      () => LevelRepositoryImpl(locator.get(), locator.get()),
    );
    locator.registerFactory<ScoreAttemptRepository>(
      () => ScoreAttemptRepositoryImpl(locator.get()),
    );

    locator.registerFactory(
      () => SoundChoiceDatasource(SharedPreferencesAsync()),
    );

    locator.registerLazySingleton<SoundChoiceRepository>(
      () => SoundChoiceRepositoryImpl(
        locator.get(),
        store: SoundChoiceSaveStore(),
      ),
    );

    locator.registerFactory(
      () => MidiShortcutsDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory<MidiShortcutRepository>(
      () => MidiShortcutRepositoryImpl(locator.get()),
    );

    locator.registerFactory(
      () => ScreenViewDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory(
      () => AudioOutputChoiceDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory<ScreenViewRepository>(
      () => ScreenViewRepositoryImpl(locator.get()),
    );

    locator.registerFactory(() => SettingsDatasource(SharedPreferencesAsync()));
    locator.registerFactory<SettingsRepository>(
      () => SettingsRepositoryImpl(locator.get()),
    );

    locator.registerFactory(() => const ClipboardDatasource());
    locator.registerFactory<SelectionExportRepository>(
      () => SelectionExportRepositoryImpl(locator.get(), const [
        TextSelectionFormat(),
      ]),
    );

    locator.registerFactory(
      () => SongPlacesDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory<SongPlaceRepository>(
      () => SongPlaceRepositoryImpl(locator.get()),
    );

    locator.registerFactory(
      () => FingeringsDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory<FingeringRepository>(
      () => FingeringRepositoryImpl(locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => SoundPresetsDatasource(SharedPreferencesAsync()),
    );
    locator.registerFactory(() => const BuiltInSoundPresetsDatasource());
    locator.registerFactory<SoundPresetRepository>(
      () => SoundPresetRepositoryImpl(locator.get(), locator.get()),
    );

    locator.registerLazySingleton<PlayAlongRepository>(
      () => PlayAlongRepositoryImpl(store: PlayAlongProgressStore()),
    );
    locator.registerFactory<SheetWritingFactory>(
      () => const SheetWritingFactoryImpl(),
    );
    locator.registerFactory<PlayAlongNotesFactory>(
      () => const PlayAlongNotesFactoryImpl(),
    );
    locator.registerFactory<PrimaryPitchFactory>(
      () => const PrimaryPitchFactoryImpl(),
    );
    locator.registerFactory<FileManagerRepository>(
      () => FileManagerRepositoryImpl(locator.get()),
    );
    locator.registerFactory<SessionExportRepository>(
      () => SessionExportRepositoryImpl(locator.get(), locator.get()),
    );

    locator.registerLazySingleton(
      () => SandboxMessagesController(store: SandboxMessagesStore()),
    );

    locator.registerFactory(
      () => const AuthDestinationSettings(requiresVerifiedEmail: true),
    );
    locator.registerLazySingleton<AuthAdapter>(() => _sandboxAuth(locator));
    locator.registerFactory<AccountRepository>(
      () => AccountRepositoryImpl(locator.get()),
    );
  }

  static AuthAdapter _sandboxAuth(GetIt locator) => createSandboxAuthAdapter(
    InMemoryAuthSessionDatasource(),
    SandboxAuthDatasource(
      SandboxAccountsDatasource(
        PreferencesAuthSessionDatasource(
          SharedPreferencesAsync(),
          storageKey: 'sandbox_auth_accounts',
        ),
      ),
      store: SandboxAuthStore(),
      onMessageSent: locator.get<SandboxMessagesController>().receive,
      responseDelay: const Duration(milliseconds: 500),
    ),
  );

  static T get<T extends Object>() => _app.get<T>();
}
