import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_place_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/song_place_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/fingering_request_mode.dart';
import 'package:vaibe_piano/src/domain/dto/entities/fingering_paste_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/fingering_repository.dart';
import 'package:vaibe_piano/src/domain/dto/entities/audio_output_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_device_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_input_status_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_step_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcut.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_hands.dart';
import 'package:vaibe_piano/src/domain/repositories/midi_shortcut_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/selection_export_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/sound_preset_repository.dart';
import 'package:vaibe_piano/src/external/repositories/sound_preset_repository_impl.dart';
import 'package:vaibe_piano/src/domain/dto/entities/piano_control.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_preset_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/selection_export.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sheet_selection_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/recent_song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/audio_output_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/metronome_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/midi_input_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/piano_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/play_along_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/song_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/sound_repository.dart';

class FakeSoundRepository implements SoundRepository {
  Result<List<InstrumentEntity>> instruments = const Result.success([
    InstrumentEntity.synthPiano,
  ]);
  final List<InstrumentEntity> selected = [];
  Result<bool> chosen = const Result.success(false);
  final List<String> chooseLabels = [];

  @override
  Future<Result<bool>> chooseSoundFont({required String label}) async {
    chooseLabels.add(label);
    return chosen;
  }

  @override
  Future<Result<void>> start() async => const Result.success();

  @override
  Future<Result<List<InstrumentEntity>>> listInstruments() async => instruments;

  @override
  Future<Result<void>> selectInstrument(InstrumentEntity instrument) async {
    selected.add(instrument);
    return const Result.success();
  }

  @override
  Future<void> stop() async {}
}

class FakePianoRepository implements PianoRepository {
  final List<MidiEvent> performed = [];
  int releases = 0;

  @override
  void perform(MidiEvent event) => performed.add(event);

  @override
  void releaseAll() => releases++;
}

class FakeMidiInputRepository implements MidiInputRepository {
  void Function(MidiInputStatusEntity status)? onStatus;
  void Function(MidiEvent event)? onEvent;
  void Function(Failure failure)? onFailure;

  @override
  void watch({
    required void Function(MidiInputStatusEntity status) onStatus,
    required void Function(MidiEvent event) onEvent,
    required void Function(Failure failure) onFailure,
  }) {
    this.onStatus = onStatus;
    this.onEvent = onEvent;
    this.onFailure = onFailure;
  }

  @override
  void connect(MidiDeviceEntity device) => onStatus?.call(
    MidiInputStatusEntity(devices: [device], connected: device),
  );

  @override
  void disconnect() => onStatus?.call(const MidiInputStatusEntity());

  @override
  void stopWatching() {
    onStatus = null;
    onEvent = null;
    onFailure = null;
  }
}

class FakeAudioOutputRepository implements AudioOutputRepository {
  @override
  Future<Result<List<AudioOutputEntity>>> listOutputs() async =>
      const Result.success([AudioOutputEntity(id: 1, name: 'Speakers')]);

  @override
  Future<Result<void>> selectOutput(AudioOutputEntity? output) async =>
      const Result.success();
}

class FakeMetronomeRepository implements MetronomeRepository {
  bool running = false;

  @override
  void start(
    MetronomeSettingsEntity settings, {
    required void Function(int beat) onBeat,
  }) {
    running = true;
    onBeat(0);
  }

  @override
  void update(MetronomeSettingsEntity settings) {}

  @override
  void stop() => running = false;

  final List<int> steps = [];

  @override
  void playStep(MetronomeSettingsEntity settings, int step) => steps.add(step);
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
}

class FakePlayAlongRepository implements PlayAlongRepository {
  final List<int> played = [];
  bool started = false;

  @override
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHands hands,
    required double from,
    double? until,
    required void Function(PlayAlongStepEntity? step) onStep,
  }) {
    started = true;
    startedFrom.add(from);
  }

  final List<double> startedFrom = [];

  @override
  void notePlayed(int note) => played.add(note);

  @override
  void stop() => started = false;

  List<PlayAlongNoteEntity> notes = const [];

  @override
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  }) => notes;
}

class FakeMidiShortcutRepository implements MidiShortcutRepository {
  Result<Map<MidiShortcut, int>> loaded = const Result.success({});
  final List<Map<MidiShortcut, int>> saved = [];

  @override
  Future<Result<Map<MidiShortcut, int>>> load() async => loaded;

  @override
  Future<Result<void>> save(Map<MidiShortcut, int> shortcuts) async {
    saved.add(shortcuts);
    return const Result.success();
  }
}

class FakeSelectionExportRepository implements SelectionExportRepository {
  final List<(SheetSelectionEntity, SelectionExport)> copied = [];

  @override
  Future<Result<void>> copy(
    SongEntity song,
    SheetSelectionEntity selection, {
    required SelectionExport export,
  }) async {
    copied.add((selection, export));
    return const Result.success();
  }
}

class FakeSoundPresetRepository implements SoundPresetRepository {
  final Map<String, Map<PianoControl, double>> saved = {};

  @override
  Future<Result<List<SoundPresetEntity>>> list() async => Result.success([
    ...SoundPresetRepositoryImpl.builtIn,
    for (final MapEntry(:key, :value) in saved.entries)
      SoundPresetEntity(name: key, controls: value),
  ]);

  @override
  Future<Result<void>> save(
    String name,
    Map<PianoControl, double> controls,
  ) async {
    saved[name] = controls;
    return const Result.success();
  }

  @override
  Future<Result<void>> delete(String name) async {
    saved.remove(name);
    return const Result.success();
  }
}

class FakeFingeringRepository implements FingeringRepository {
  // What pasting puts on the song; the song as it was when null.
  SongEntity? pasted;
  int notes = 0;
  int failed = 0;
  int cleared = 0;
  final List<(SheetSelectionEntity, bool, bool, FingeringRequestMode)>
  requests = [];

  @override
  Future<Result<SongEntity>> apply(String path, SongEntity song) async =>
      Result.success(song);

  @override
  Future<Result<void>> request(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool right,
    required bool left,
    required FingeringRequestMode mode,
    required bool explain,
  }) async {
    requests.add((selection, right, left, mode));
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
