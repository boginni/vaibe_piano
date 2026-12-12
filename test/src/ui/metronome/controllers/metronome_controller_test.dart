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

  void bar() {
    for (final beat in [1, 2, 3, 0]) {
      repository.beat!(beat);
    }
  }

  test('given the metronome stopped '
      'when a rhythm is previewed '
      'then a bar of it is heard, and nothing is set', () {
    controller.previewRhythm(MetronomeRhythmEnum.triplets);

    expect(repository.started.single.rhythm, MetronomeRhythmEnum.triplets);
    expect(store.previewing, MetronomeRhythmEnum.triplets);
    expect(store.running, isFalse);

    bar();

    expect((repository.running, store.previewing), (false, null));
    expect(store.settings, isA<MetronomeSettingsEntity>());
    expect(store.settings.rhythm, MetronomeRhythmEnum.beats);
  });

  test('given the metronome running '
      'when a sound is previewed to its end '
      'then it goes on with its own', () {
    controller
      ..start()
      ..previewSound(MetronomeTickSoundEnum.cowbell);

    bar();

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
