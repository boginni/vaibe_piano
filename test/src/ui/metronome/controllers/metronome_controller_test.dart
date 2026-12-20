import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_controller.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeMetronomeRepository repository;
  late MetronomeStore store;
  late MetronomeController controller;

  setUp(() {
    repository = FakeMetronomeRepository();
    controller = MetronomeController(
      repository,
      store: store = MetronomeStore(),
    );
  });

  Future<void> bar() async {
    for (final beat in [1, 2, 3, 0]) {
      repository.beat(beat);
    }

    await pumpEventQueue();
  }

  test('given the metronome stopped '
      'when a rhythm is previewed '
      'then a bar of it is heard, and nothing is set', () async {
    controller.previewRhythm(MetronomeRhythmEnum.triplets);
    await pumpEventQueue();

    expect(repository.started.single.rhythm, MetronomeRhythmEnum.triplets);
    expect(store.previewing, MetronomeRhythmEnum.triplets);
    expect(store.running, isFalse);

    await bar();

    expect((repository.running, store.previewing), (false, null));
    expect(store.settings, isA<MetronomeSettingsEntity>());
    expect(store.settings.rhythm, MetronomeRhythmEnum.beats);
  });

  test('given a song in 3/4 at 60 and four clicks for each of its beats '
      'when the music goes through a bar, synced '
      'then each sixteenth is a beat, and the bar starts where it did', () {
    controller
      ..setSong(bpm: 60, beatsPerBar: 3)
      ..setSync(true)
      ..setClicksPerSongBeat(4);

    expect((store.heard.bpm, store.heard.beatsPerBar), (240, 12));
    expect((store.inSongBeats.bpm, store.inSongBeats.beatsPerBar), (60, 3));

    for (var i = 0; i < 31; i++) {
      controller.musicMoved(i / 10, (i + 1) / 10);
    }

    expect(repository.beats, [for (var i = 0; i < 12; i++) i, 0]);
  });

  test('given four clicks for each beat of a song '
      'when the sync is off, or the song is counted in '
      'then they are not used', () {
    controller
      ..setClicksPerSongBeat(4)
      ..setBpm(90)
      ..setCountIn(2)
      ..setSong(bpm: 60, beatsPerBar: 3);

    expect((store.heard.bpm, store.heard.beatsPerBar), (90, 4));

    controller
      ..setSync(true)
      ..countIn();

    expect((repository.counted?.bpm, repository.counted?.beatsPerBar), (60, 3));
  });

  test('given the metronome running '
      'when a sound is previewed to its end '
      'then it goes on with its own', () async {
    controller
      ..start()
      ..previewSound(MetronomeTickSoundEnum.cowbell);
    await pumpEventQueue();

    await bar();

    expect(store.running, isTrue);
    expect(repository.running, isTrue);
    expect(repository.started.map((s) => s.tickSound), [
      MetronomeTickSoundEnum.click,
      MetronomeTickSoundEnum.cowbell,
      MetronomeTickSoundEnum.click,
    ]);
  });

  test('given a sound being previewed '
      'when it is asked again '
      'then it stops', () {
    controller
      ..previewSound(MetronomeTickSoundEnum.hiHat)
      ..previewSound(MetronomeTickSoundEnum.hiHat);

    expect((repository.running, store.previewing), (false, null));
  });
}
