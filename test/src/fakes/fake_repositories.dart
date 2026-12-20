import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:vaibe_piano/src/domain/dto/entities/recommended_sound_fonts/recommended_sound_font_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/recommended_sound_fonts/recommended_sound_fonts_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/browser_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/recommended_sound_fonts_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_preview_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/sound_font_preview_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/open_with_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/tray_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/app/tray_menu_entity.dart';
import 'package:metronome/metronome.dart';
import 'package:vaibe_piano/src/domain/dto/entities/account/account_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/levels/level_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/levels/level_progress_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/levels/level_tier_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/scoring/score_attempt_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_choice_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/level_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/score_attempt_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/sound_choice_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/about/app_info_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/local_files/local_folder_enum.dart';
import 'package:vaibe_piano/src/domain/repositories/account_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/app_info_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/local_files_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_session_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/session_export_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_place_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/song_place_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/fingering_paste_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/file_manager_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/fingering_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_outputs_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/opened_sound_font_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/default_sound_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/midi_device_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/microphone_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/midi_input_status_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_step_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hold_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/repositories/midi_shortcut_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/selection_export_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/sound_preset_repository.dart';
import 'package:vaibe_piano/src/external/datasources/built_in_sound_presets_datasource.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_presets/sound_preset_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/selection_export_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/sheet_selection_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/recent_song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/audio_output_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/metronome_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/midi_input_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/synth_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/play_along_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/song_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/sound_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_view_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/screen_view_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/settings_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/synth_channel_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/score_instrument_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/microphone_input_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/records/note_start_record.dart';

class FakeSoundRepository implements SoundRepository {
  Result<DefaultSoundSettingsEntity> defaultSettings = const Result.success(
    DefaultSoundSettingsEntity(
      sounds: [SoundEntity.synthPiano],
      playerSound: SoundEntity.synthPiano,
      playerChannel: SynthChannelEntity.input,
    ),
  );

  @override
  Future<Result<DefaultSoundSettingsEntity>> startAudio() async {
    if (defaultSettings.isSuccess) {
      final DefaultSoundSettingsEntity(:playerChannel, :playerSound) =
          defaultSettings.success;
      await selectSound(playerChannel, playerSound);
    }
    return defaultSettings;
  }

  List<SoundFontEntity> soundFonts = [];

  @override
  Future<Result<List<SoundFontEntity>>> listSoundFontsByLastUsed() async =>
      Result.success(soundFonts);

  Result<SoundFontEntity?> picked = const Result.success();
  final List<String> pickLabels = [];

  @override
  Future<Result<SoundFontEntity?>> pickSoundFontFile({
    required String label,
  }) async {
    pickLabels.add(label);
    return picked;
  }

  Result<List<SoundEntity>> soundsOfSoundFont = const Result.success([
    SoundEntity.synthPiano,
  ]);
  SoundEntity? defaultSound;
  final List<SoundFontEntity> opened = [];

  SoundFontEntity? inUse;

  void lastUsedSoundFontHas(Result<List<SoundEntity>> sounds) {
    soundFonts = const [SoundFontEntity('/fonts/last_used.sf2')];
    inUse = soundFonts.first;
    soundsOfSoundFont = sounds;
  }

  @override
  Future<Result<SoundFontEntity?>> soundFontInUse() async =>
      Result.success(inUse);

  int closedSoundFonts = 0;

  @override
  Future<Result<DefaultSoundSettingsEntity>> closeSoundFont() async {
    closedSoundFonts++;
    inUse = null;
    return defaultSettings;
  }

  @override
  Future<Result<OpenedSoundFontEntity>> openSoundFont(
    SoundFontEntity soundFont,
  ) async {
    opened.add(soundFont);
    if (soundsOfSoundFont.isSuccess) {
      soundFonts = [soundFont, ...soundFonts.where((s) => s != soundFont)];
      inUse = soundFont;
    }
    return soundsOfSoundFont.isFailure
        ? Result.failure(soundsOfSoundFont.failure)
        : Result.success(
            OpenedSoundFontEntity(
              soundFont: soundFont,
              sounds: soundsOfSoundFont.success,
              defaultSound: defaultSound ?? soundsOfSoundFont.success.first,
            ),
          );
  }

  final List<SoundEntity> selected = [];
  final List<(SynthChannelEntity, SoundEntity)> selectedOn = [];

  @override
  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  ) async {
    selected.add(sound);
    selectedOn.add((channel, sound));
    return const Result.success();
  }

  final List<Set<SoundEntity>> preloaded = [];

  @override
  Future<Result<void>> preloadSounds(Set<SoundEntity> sounds) async {
    preloaded.add(sounds);
    return const Result.success();
  }

  final Map<String, SoundEntity> matches = {};
  final List<SynthChannelEntity> dropped = [];

  @override
  Future<Result<Map<String, SoundEntity>>> chooseSoundsByPart(
    Iterable<ScoreInstrumentEntity> instruments, {
    required SoundEntity playerSound,
  }) async => Result.success({
    for (final instrument in instruments)
      instrument.part: matches[instrument.name] ?? playerSound,
  });

  @override
  Future<Result<void>> dropChannel(SynthChannelEntity channel) async {
    dropped.add(channel);
    return const Result.success();
  }

  @override
  Future<Result<void>> stop() async => const Result.success();
}

class FakeSynthRepository implements SynthRepository {
  final List<(SynthChannelEntity, MidiEvent)> performedOn = [];
  final List<SynthChannelEntity> released = [];
  int releases = 0;

  List<MidiEvent> get performed => [for (final (_, e) in performedOn) e];

  List<MidiEvent> performedBy(SynthChannelEntity channel) => [
    for (final (c, e) in performedOn)
      if (c == channel) e,
  ];

  @override
  Future<Result<void>> perform(
    SynthChannelEntity channel,
    MidiEvent event,
  ) async {
    performedOn.add((channel, event));
    return const Result.success();
  }

  @override
  Future<Result<void>> release(SynthChannelEntity channel) async {
    released.add(channel);
    return const Result.success();
  }

  @override
  Future<Result<void>> releaseAll() async {
    releases++;
    return const Result.success();
  }

  bool reverbAdded = false;

  @override
  Future<Result<void>> setReverbAdded(bool added) async {
    reverbAdded = added;
    return const Result.success();
  }
}

class FakeMidiInputRepository implements MidiInputRepository {
  final statuses = StreamController<Result<MidiInputStatusEntity>>.broadcast(
    sync: true,
  );
  final events = StreamController<MidiEvent>.broadcast(sync: true);

  bool get isWatched => events.hasListener;

  /// As a keyboard does when a key is pressed.
  void send(MidiEvent event) => events.add(event);

  @override
  Stream<Result<MidiInputStatusEntity>> watchStatus() => statuses.stream;

  @override
  Stream<MidiEvent> watchEvents() => events.stream;

  @override
  Future<Result<void>> connect(MidiDeviceEntity device) async {
    statuses.add(
      Result.success(
        MidiInputStatusEntity(devices: [device], connected: device),
      ),
    );
    return const Result.success();
  }

  @override
  Future<Result<void>> disconnect() async {
    statuses.add(const Result.success(MidiInputStatusEntity()));
    return const Result.success();
  }
}

class FakeAudioOutputRepository implements AudioOutputRepository {
  @override
  Future<Result<List<AudioOutputEntity>>> listOutputs() async =>
      const Result.success([AudioOutputEntity(id: 1, name: 'Speakers')]);

  AudioOutputsEntity saved = const AudioOutputsEntity();
  final List<AudioOutputsEntity> used = [];

  @override
  Future<Result<void>> use(AudioOutputsEntity outputs) async {
    used.add(outputs);
    return const Result.success();
  }

  @override
  Future<Result<void>> keep(AudioOutputsEntity outputs) async {
    saved = outputs;
    return const Result.success();
  }

  @override
  Future<Result<AudioOutputsEntity>> kept() async => Result.success(saved);
}

class FakeMetronomeRepository implements MetronomeRepository {
  bool running = false;

  final ticks = StreamController<Result<MetronomeTick>>.broadcast();

  /// As the clock does on each beat.
  void beat(int beat, {int? left}) =>
      ticks.add(Result.success(MetronomeTick(beat: beat, left: left)));

  @override
  Stream<Result<MetronomeTick>> watchBeats() => ticks.stream;

  @override
  Future<Result<void>> start(MetronomeSettingsEntity settings) async {
    running = true;
    started.add(settings);
    beat(0);
    return const Result.success();
  }

  final List<MetronomeSettingsEntity> started = [];

  MetronomeSettingsEntity saved = const MetronomeSettingsEntity();

  @override
  Future<Result<MetronomeSettingsEntity>> load() async => Result.success(saved);

  @override
  Future<Result<void>> save(MetronomeSettingsEntity settings) async {
    saved = settings;
    return const Result.success();
  }

  @override
  Future<Result<void>> flush() async => const Result.success();

  Completer<bool>? counting;
  MetronomeSettingsEntity? counted;

  @override
  Future<Result<bool>> countIn(MetronomeSettingsEntity settings) async {
    counted = settings;
    beat(0, left: settings.countIn);
    return Result.success(await (counting = Completer<bool>()).future);
  }

  @override
  Future<Result<void>> update(MetronomeSettingsEntity settings) async =>
      const Result.success();

  @override
  Future<Result<void>> stop() async {
    running = false;
    if (counting case final waiting? when !waiting.isCompleted) {
      waiting.complete(false);
    }
    return const Result.success();
  }

  final List<int> beats = [];

  @override
  Future<Result<void>> playTick(
    MetronomeSettingsEntity settings,
    MetronomeTick tick,
  ) async {
    beats.add(tick.beat);
    return const Result.success();
  }
}

class FakeSongRepository implements SongRepository {
  Result<String?> picked = const Result.success(null);
  Result<SongEntity>? song;
  final List<String> loaded = [];
  List<RecentSongEntity> recentSongs = [];

  @override
  Future<Result<String?>> pick({required String label}) async => picked;

  @override
  Future<Result<SongEntity>> load(String path) async {
    loaded.add(path);
    return song!;
  }

  final List<LevelEntity> levels = [];

  @override
  Future<Result<SongEntity>> loadLevel(LevelEntity level) async {
    levels.add(level);
    open = false;
    return song!;
  }

  @override
  Future<Result<List<RecentSongEntity>>> recent() async =>
      Result.success(recentSongs);

  @override
  Future<Result<void>> forget(String path) async {
    recentSongs = [
      for (final s in recentSongs)
        if (s.path != path) s,
    ];
    return const Result.success();
  }

  bool open = true;

  @override
  Future<Result<bool>> wasOpen() async => Result.success(open);

  @override
  Future<Result<void>> closed() async {
    open = false;
    return const Result.success();
  }
}

class FakePlayAlongRepository implements PlayAlongRepository {
  final List<int> played = [];
  bool started = false;
  final List<double> startedFrom = [];

  @override
  Future<Result<PlayAlongStepEntity?>> start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  }) async {
    started = true;
    startedFrom.add(fromQuarters);
    return const Result.success(null);
  }

  @override
  Future<Result<bool>> notePlayed(int note) async {
    played.add(note);
    return const Result.success(false);
  }

  @override
  Future<Result<PlayAlongStepEntity?>> waitedStep() async =>
      const Result.success(null);

  @override
  Future<Result<PlayAlongStepEntity?>> startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  }) async {
    started = true;
    startedFrom.add(fromQuarters);
    return const Result.success(null);
  }

  @override
  Future<Result<int>> countLiveNotes() async => const Result.success(0);

  @override
  Future<Result<double?>> strike(
    int note, {
    required double quarters,
    required double window,
  }) async {
    played.add(note);
    return const Result.success(null);
  }

  @override
  Future<Result<List<NoteStartRecord>>> pass(
    double quarters, {
    required double window,
  }) async => const Result.success([]);

  @override
  Future<Result<List<NoteHoldEntity>>> heldPastEnd(
    double quarters, {
    required double window,
  }) async => const Result.success([]);

  @override
  Future<Result<List<NoteHoldEntity>>> release(
    int note, {
    required double quarters,
    required double window,
  }) async => const Result.success([]);

  @override
  Future<Result<List<NoteHoldEntity>>> pedal({
    required bool isPressed,
    required double quarters,
    required double window,
  }) async => const Result.success([]);

  @override
  Future<Result<PlayAlongStepEntity?>> upcoming() async =>
      const Result.success(null);

  @override
  Future<Result<void>> stop() async {
    started = false;
    return const Result.success();
  }
}

class FakeMidiShortcutRepository implements MidiShortcutRepository {
  Result<MidiShortcutsEntity> loaded = const Result.success(
    MidiShortcutsEntity(),
  );
  final List<MidiShortcutsEntity> saved = [];

  @override
  Future<Result<MidiShortcutsEntity>> load() async => loaded;

  @override
  Future<Result<void>> save(MidiShortcutsEntity shortcuts) async {
    saved.add(shortcuts);
    return const Result.success();
  }
}

class FakeScreenViewRepository implements ScreenViewRepository {
  Result<ScreenViewEntity> loaded = const Result.success(
    ScreenViewEntity(),
  );
  final List<ScreenViewEntity> saved = [];

  @override
  Future<Result<ScreenViewEntity>> load() async => loaded;

  @override
  Future<Result<void>> save(ScreenViewEntity view) async {
    saved.add(view);
    return const Result.success();
  }
}

class FakeSettingsRepository implements SettingsRepository {
  Result<SettingsEntity> loaded = const Result.success(SettingsEntity());
  Result<void> saving = const Result.success();
  final List<SettingsEntity> saved = [];

  @override
  Future<Result<SettingsEntity>> load() async => loaded;

  @override
  Future<Result<void>> save(SettingsEntity settings) async {
    saved.add(settings);
    return saving;
  }
}

class FakeSelectionExportRepository implements SelectionExportRepository {
  final List<(SheetSelectionEntity, SelectionExportEnum)> copied = [];

  @override
  Future<Result<void>> copy(
    SongEntity song,
    SheetSelectionEntity selection, {
    required SelectionExportEnum exportFormat,
  }) async {
    copied.add((selection, exportFormat));
    return const Result.success();
  }
}

class FakeSoundPresetRepository implements SoundPresetRepository {
  final Map<String, Map<SoundControlEnum, double>> saved = {};
  final Map<BuiltInSoundPresetEnum, Map<SoundControlEnum, double>> edited = {};
  List<String> recentIds = [];

  @override
  Future<Result<List<SoundPresetEntity>>> list() async => Result.success([
    for (final preset in await const BuiltInSoundPresetsDatasource().read())
      if (edited[preset.builtIn] case final controls?)
        SoundPresetEntity(
          builtIn: preset.builtIn,
          controls: controls,
          edited: true,
        )
      else
        preset,
    for (final MapEntry(:key, :value) in saved.entries)
      SoundPresetEntity(name: key, controls: value),
  ]);

  @override
  Future<Result<void>> save(
    String name,
    Map<SoundControlEnum, double> controls,
  ) async {
    saved[name] = controls;
    return const Result.success();
  }

  @override
  Future<Result<void>> delete(String name) async {
    saved.remove(name);
    return const Result.success();
  }

  @override
  Future<Result<void>> editBuiltIn(
    BuiltInSoundPresetEnum preset,
    Map<SoundControlEnum, double> controls,
  ) async {
    edited[preset] = controls;
    return const Result.success();
  }

  @override
  Future<Result<void>> restoreBuiltIn(BuiltInSoundPresetEnum preset) async {
    edited.remove(preset);
    return const Result.success();
  }

  @override
  Future<Result<List<String>>> recent() async => Result.success(recentIds);

  @override
  Future<Result<void>> used(SoundPresetEntity preset) async {
    recentIds = [preset.id, ...recentIds.where((id) => id != preset.id)];
    return const Result.success();
  }
}

class FakeFingeringRepository implements FingeringRepository {
  SongEntity? pasted;
  int notes = 0;
  int failed = 0;
  int cleared = 0;
  final List<(SheetSelectionEntity, bool, bool, FingeringRequestModeEnum)>
  requests = [];

  @override
  Future<Result<SongEntity>> apply(String path, SongEntity song) async =>
      Result.success(song);

  @override
  Future<Result<void>> request(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool isRightHand,
    required bool isLeftHand,
    required FingeringRequestModeEnum mode,
    required bool shouldExplain,
  }) async {
    requests.add((selection, isRightHand, isLeftHand, mode));
    return const Result.success();
  }

  @override
  Future<Result<FingeringPasteEntity>> paste(
    String path,
    SongEntity song,
  ) async => Result.success(
    FingeringPasteEntity(
      song: pasted ?? song,
      asked: true,
      found: notes,
      notes: notes,
      failed: failed,
      canRetry: failed > 0,
    ),
  );

  @override
  Future<Result<void>> retry() async => const Result.success();

  @override
  Future<Result<SongEntity>> clear(String path, SongEntity song) async {
    cleared++;
    return Result.success(song);
  }
}

class FakeSongPlaceRepository implements SongPlaceRepository {
  final Map<String, SongPlaceEntity> places = {};
  int saves = 0;

  @override
  Future<Result<SongPlaceEntity?>> read(String path) async =>
      Result.success(places[path]);

  @override
  Future<Result<void>> save(String path, SongPlaceEntity place) async {
    saves++;
    places[path] = place;
    return const Result.success();
  }
}

class FakeMicrophoneInputRepository implements MicrophoneInputRepository {
  final notes = StreamController<MidiEvent>.broadcast(sync: true);
  final pitches = StreamController<Result<List<HeardPitchEntity>>>.broadcast(
    sync: true,
  );
  Result<void> started = const Result.success();
  int stops = 0;
  MicrophoneEntity? device;

  bool get isWatched => notes.hasListener;

  void hearNote(MidiEvent event) => notes.add(event);

  void hear(List<HeardPitchEntity> heardPitches) =>
      pitches.add(Result.success(heardPitches));
  List<MicrophoneEntity> microphones = const [
    MicrophoneEntity(id: 'built-in', name: 'Built-in microphone'),
    MicrophoneEntity(id: 'usb', name: 'USB microphone'),
  ];

  @override
  Future<Result<List<MicrophoneEntity>>> listMicrophones() async =>
      Result.success(microphones);

  @override
  Future<Result<void>> startListening({MicrophoneEntity? device}) async {
    this.device = device;
    return started;
  }

  @override
  Stream<MidiEvent> watchNotes() => notes.stream;

  @override
  Stream<Result<List<HeardPitchEntity>>> watchPitches() => pitches.stream;

  @override
  Future<Result<void>> stopListening() async {
    stops++;
    return const Result.success();
  }

  PitchSettingsEntity? used;
  Result<PitchSettingsEntity> saved = const Result.success(
    PitchSettingsEntity(),
  );
  PitchSettingsEntity? kept;

  @override
  Future<Result<void>> usePitchSettings(PitchSettingsEntity settings) async {
    used = settings;
    return const Result.success();
  }

  @override
  Future<Result<PitchSettingsEntity>> savedPitchSettings() async => saved;

  @override
  Future<Result<void>> savePitchSettings(PitchSettingsEntity settings) async {
    kept = settings;
    return const Result.success();
  }
}

class FakeSessionExportRepository implements SessionExportRepository {
  final List<PlayedSessionEntity> exported = [];

  Result<String> result = const Result.success('/home/exports/session.txt');

  @override
  Future<Result<String>> export(PlayedSessionEntity session) async {
    exported.add(session);
    return result;
  }

  int opened = 0;

  @override
  Future<Result<void>> openFolder() async {
    opened++;
    return const Result.success(null);
  }
}

class FakeAccountRepository implements AccountRepository {
  AccountEntity account = const AccountEntity(id: 'guest-1', isGuest: true);
  final accounts = StreamController<Result<AccountEntity>>.broadcast();
  int signOuts = 0;

  @override
  Future<Result<AccountEntity>> start() async => Result.success(account);

  @override
  Stream<Result<AccountEntity>> watch() => accounts.stream;

  @override
  Future<Result<AccountEntity>> signOut() async {
    signOuts++;
    return Result.success(
      account = const AccountEntity(id: 'guest-2', isGuest: true),
    );
  }
}

class FakeSoundChoiceRepository implements SoundChoiceRepository {
  SoundChoiceEntity? kept;
  int flushes = 0;

  @override
  Future<Result<SoundChoiceEntity?>> read() async => Result.success(kept);

  @override
  Future<Result<void>> save(SoundChoiceEntity choice) async {
    kept = choice;
    return const Result.success();
  }

  @override
  Future<Result<void>> flush() async {
    flushes++;
    return const Result.success();
  }
}

class FakeScoreAttemptRepository implements ScoreAttemptRepository {
  final Map<String, List<ScoreAttemptEntity>> attempts = {};

  @override
  Future<Result<List<ScoreAttemptEntity>>> list(String path) async =>
      Result.success([...?attempts[path]]);

  @override
  Future<Result<void>> save(String path, ScoreAttemptEntity attempt) async {
    attempts[path] = [attempt, ...?attempts[path]];
    return const Result.success();
  }

  @override
  Future<Result<void>> delete(String path, ScoreAttemptEntity attempt) async {
    attempts[path]?.remove(attempt);
    return const Result.success();
  }
}

class FakeLevelRepository implements LevelRepository {
  FakeLevelRepository([this.attempts]);

  static const level = LevelEntity(
    id: 'fixture',
    number: 1,
    title: 'Level song',
    composer: 'Traditional',
    tier: LevelTierEnum.beginner,
    file: 'fixture.musicxml',
  );

  final FakeScoreAttemptRepository? attempts;

  @override
  Future<Result<List<LevelProgressEntity>>> list() async {
    final saved = attempts?.attempts[level.path] ?? const [];
    return Result.success([
      LevelProgressEntity(
        level: level,
        best: saved.isEmpty
            ? null
            : saved.map((a) => a.score).reduce((a, b) => a > b ? a : b),
        attempts: saved.length,
      ),
    ]);
  }
}

class FakeLocalFilesRepository implements LocalFilesRepository {
  Result<void> prepared = const Result.success();
  int prepares = 0;
  final List<LocalFolderEnum> opened = [];
  Result<void> opening = const Result.success();

  @override
  Future<Result<void>> prepare() async {
    prepares++;
    return prepared;
  }

  @override
  Future<Result<Map<LocalFolderEnum, String>>> folders() async =>
      Result.success({
        for (final folder in LocalFolderEnum.values)
          folder: '/home/player/${folder.name}',
      });

  @override
  Future<Result<void>> open(LocalFolderEnum folder) async {
    opened.add(folder);
    return opening;
  }
}

class FakeAppInfoRepository implements AppInfoRepository {
  @override
  Future<Result<AppInfoEntity>> read() async =>
      const Result.success(AppInfoEntity(version: '1.2.3', build: '4'));
}

class FakeOpenWithRepository implements OpenWithRepository {
  Result<OpenedFileEntity?> launched = const Result.success(null);
  Result<void> registered = const Result.success(null);
  int registrations = 0;
  final sentFiles = StreamController<Result<OpenedFileEntity>>.broadcast();

  @override
  Future<Result<OpenedFileEntity?>> launchFile() async => launched;

  @override
  Stream<Result<OpenedFileEntity>> watch() => sentFiles.stream;

  /// As a file manager's "Open with" does while the app runs.
  void send(OpenedFileEntity file) => sentFiles.add(Result.success(file));

  @override
  Future<Result<void>> registerWithSystem() async {
    registrations++;

    return registered;
  }
}

class FakeTrayRepository implements TrayRepository {
  final List<TrayMenuEntity> kept = [];
  int stops = 0;
  int hides = 0;
  bool hidingOnExit = false;

  @override
  Future<Result<void>> keepRunning(TrayMenuEntity menu) async {
    kept.add(menu);

    return const Result.success();
  }

  @override
  Future<Result<void>> stopKeepingRunning() async {
    stops++;

    return const Result.success();
  }

  @override
  Future<Result<bool>> hidesOnExitRequest() async =>
      Result.success(hidingOnExit);

  @override
  Future<Result<void>> hideWindow() async {
    hides++;

    return const Result.success();
  }
}

class FakeSoundFontPreviewRepository implements SoundFontPreviewRepository {
  Result<List<SoundEntity>> sounds = const Result.success([]);
  Result<void> prepared = const Result.success();
  final List<SoundFontEntity> opened = [];
  final List<SoundEntity> preparedSounds = [];
  int closes = 0;

  /// Held until completed, to let go of a sound before it is ready.
  Completer<void>? preparing;

  @override
  Future<Result<SoundFontPreviewEntity>> open(SoundFontEntity soundFont) async {
    opened.add(soundFont);
    return sounds.isFailure
        ? Result.failure(sounds.failure)
        : Result.success(
            SoundFontPreviewEntity(
              soundFont: soundFont,
              sizeInBytes: 3 * 1024 * 1024,
              sounds: sounds.success,
            ),
          );
  }

  @override
  Future<Result<void>> prepare(SoundEntity sound) async {
    preparedSounds.add(sound);
    await preparing?.future;
    return prepared;
  }

  @override
  Future<Result<void>> close() async {
    closes++;
    return const Result.success();
  }
}

class FakeRecommendedSoundFontsRepository
    implements RecommendedSoundFontsRepository {
  Result<RecommendedSoundFontsEntity> recommended = const Result.success(
    RecommendedSoundFontsEntity(
      soundFonts: [
        RecommendedSoundFontEntity(
          title: 'GeneralUser GS',
          website: 'https://example.com/generaluser',
          icon: null,
          descriptions: {'en': 'A light General MIDI SoundFont.'},
        ),
      ],
    ),
  );
  int lists = 0;

  @override
  Future<Result<RecommendedSoundFontsEntity>> list() async {
    lists++;
    return recommended;
  }
}

class FakeBrowserRepository implements BrowserRepository {
  Result<void> opening = const Result.success();
  final List<String> opened = [];

  @override
  Future<Result<void>> openWebsite(String url) async {
    opened.add(url);
    return opening;
  }
}

class FakeFileManagerRepository implements FileManagerRepository {
  bool canOpen = true;

  @override
  Future<Result<bool>> canOpenFolders() async => Result.success(canOpen);
}
