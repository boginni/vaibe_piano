import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:vaibe_piano/src/domain/dto/entities/audio_output_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_device_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_input_status_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_step_entity.dart';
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
}

class FakeSongRepository implements SongRepository {
  Result<String?> picked = const Result.success(null);
  Result<SongEntity>? song;
  final List<String> loaded = [];

  @override
  Future<Result<String?>> pick({required String label}) async => picked;

  @override
  Future<Result<SongEntity>> load(String path) async {
    loaded.add(path);
    return song!;
  }
}

class FakePlayAlongRepository implements PlayAlongRepository {
  final List<int> played = [];
  bool started = false;

  @override
  void start(
    SongEntity song, {
    required Set<String> parts,
    required double from,
    required void Function(PlayAlongStepEntity? step) onStep,
  }) => started = true;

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
