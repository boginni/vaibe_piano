import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/stores/synth_channels_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/synth_channel_entity.dart';
import 'package:vaibe_piano/src/external/repositories/synth_repository_impl.dart';

import '../../fakes/fake_keys_datasource.dart';

void main() {
  late FakeKeysDatasource keys;
  late SynthRepositoryImpl piano;

  setUp(() {
    keys = FakeKeysDatasource();
    piano = SynthRepositoryImpl(keys, store: SynthChannelsStore());
  });

  test('given a pressed key '
      'when it is released '
      'then the note stops', () {
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(60, 1));
    piano.perform(SynthChannelEntity.input, const NoteOffEvent(60));

    expect(keys.calls, ['on 60', 'off 60']);
  });

  test('given the pedal is down '
      'when a key is released '
      'then the note rings until the pedal lifts', () {
    piano.perform(
      SynthChannelEntity.input,
      const SustainPedalEvent(pressed: true),
    );
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(60, 1));
    piano.perform(SynthChannelEntity.input, const NoteOffEvent(60));
    expect(keys.calls, ['on 60']);

    piano.perform(
      SynthChannelEntity.input,
      const SustainPedalEvent(pressed: false),
    );
    expect(keys.calls, ['on 60', 'off 60']);
  });

  test('given a key still held '
      'when the pedal lifts '
      'then the note keeps sounding', () {
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(60, 1));
    piano.perform(
      SynthChannelEntity.input,
      const SustainPedalEvent(pressed: true),
    );
    piano.perform(
      SynthChannelEntity.input,
      const SustainPedalEvent(pressed: false),
    );

    expect(keys.calls, ['on 60']);
  });

  test('given a sustained note '
      'when its key is struck again '
      'then lifting the pedal leaves it to its key', () {
    piano.perform(
      SynthChannelEntity.input,
      const SustainPedalEvent(pressed: true),
    );
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(60, 1));
    piano.perform(SynthChannelEntity.input, const NoteOffEvent(60));
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(60, 1));
    piano.perform(
      SynthChannelEntity.input,
      const SustainPedalEvent(pressed: false),
    );

    expect(keys.calls, ['on 60', 'on 60']);
  });

  test('given knobs and the pitch wheel '
      'when moved '
      'then the sound follows', () {
    piano.perform(
      SynthChannelEntity.input,
      const ControlChangeEvent(.reverb, 0.5),
    );
    piano.perform(SynthChannelEntity.input, const PitchBendEvent(-1));

    expect(keys.calls, ['reverb 0.25', 'room 0.750 0.50', 'bend -2.0']);
  });

  test('given the reverb past 100% '
      'when it is turned up to 150% and beyond its top '
      'then the mix and the room grow, up to all reverb at 200%', () {
    piano
      ..perform(
        SynthChannelEntity.input,
        const ControlChangeEvent(.reverb, 1.5),
      )
      ..perform(SynthChannelEntity.input, const ControlChangeEvent(.reverb, 3));

    expect(keys.calls, [
      'reverb 0.75',
      'room 0.865 0.35',
      'reverb 1.0',
      'room 0.980 0.20',
    ]);
  });

  test('given the release knob '
      'when turned to 30% '
      'then each note is let go in 30% of its own release', () {
    piano.perform(
      SynthChannelEntity.input,
      const ControlChangeEvent(.release, 0.3),
    );

    expect(keys.channel('input').releaseScale, 0.3);
  });

  test('given the velocity knob at 100% '
      'when a key is struck lightly and then hard '
      'then the hard one sounds louder', () {
    piano
      ..perform(SynthChannelEntity.input, const NoteOnEvent(60, 0.2))
      ..perform(SynthChannelEntity.input, const NoteOnEvent(62, 1));

    final [light, hard] = keys.channel('input').volumes;
    expect(hard, greaterThan(light * 2));
  });

  test('given the velocity knob at 0%, as for an organ '
      'when keys are struck lightly and hard '
      'then every note sounds the same, as at a medium touch', () {
    piano
      ..perform(
        SynthChannelEntity.input,
        const ControlChangeEvent(.velocity, 0),
      )
      ..perform(SynthChannelEntity.input, const NoteOnEvent(60, 0.1))
      ..perform(SynthChannelEntity.input, const NoteOnEvent(62, 1))
      ..perform(
        SynthChannelEntity.input,
        const ControlChangeEvent(.velocity, 1),
      )
      ..perform(SynthChannelEntity.input, const NoteOnEvent(64, 100 / 127));

    final [light, hard, medium] = keys.channel('input').volumes;
    expect(light, hard);
    expect(light, closeTo(medium, 1e-9));
  });

  test('given notes outside the piano '
      'when played '
      'then nothing sounds', () {
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(10, 1));
    piano.perform(SynthChannelEntity.input, const NoteOffEvent(10));

    expect(keys.calls, isEmpty);
  });

  test('given held and sustained notes, the pedal and a bend '
      'when everything is released '
      'then no note is left ringing and the pedal is up', () {
    piano.perform(
      SynthChannelEntity.input,
      const SustainPedalEvent(pressed: true),
    );
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(60, 1));
    piano.perform(SynthChannelEntity.input, const NoteOffEvent(60));
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(64, 1));
    piano.perform(SynthChannelEntity.input, const PitchBendEvent(1));
    keys.calls.clear();

    piano.releaseAll();
    expect(keys.calls, unorderedEquals(['off 60', 'off 64', 'bend 0.0']));

    keys.calls.clear();
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(67, 1));
    piano.perform(SynthChannelEntity.input, const NoteOffEvent(67));
    piano.perform(SynthChannelEntity.input, const NoteOffEvent(64));
    expect(keys.calls, ['on 67', 'off 67']);
  });

  test('given the song and the player on the same key, the pedal down '
      'when the player lets go and lifts the pedal '
      'then only the player note stops; the song note keeps sounding', () {
    piano
      ..perform(const SynthChannelEntity.part('P1'), const NoteOnEvent(60, 1))
      ..perform(
        SynthChannelEntity.input,
        const SustainPedalEvent(pressed: true),
      )
      ..perform(SynthChannelEntity.input, const NoteOnEvent(60, 1))
      ..perform(SynthChannelEntity.input, const NoteOffEvent(60))
      ..perform(
        SynthChannelEntity.input,
        const SustainPedalEvent(pressed: false),
      );

    expect(keys.channel('part:P1').calls, ['on 60']);
    expect(keys.calls, ['on 60', 'off 60']);
  });

  test('given notes on both channels '
      'when one channel is released '
      'then the other keeps sounding', () {
    piano
      ..perform(const SynthChannelEntity.part('P1'), const NoteOnEvent(60, 1))
      ..perform(SynthChannelEntity.input, const NoteOnEvent(64, 1))
      ..release(SynthChannelEntity.input);

    expect(keys.channel('part:P1').calls, ['on 60']);
    expect(keys.calls, ['on 64', 'off 64', 'bend 0.0']);
  });

  test('given a channel already playing and one not yet '
      'when the reverb is set to be added under the note '
      'then both channels add it', () {
    piano.perform(SynthChannelEntity.input, const NoteOnEvent(60, 1));

    piano.setReverbAdded(true);
    piano.perform(
      const SynthChannelEntity.part('p1'),
      const NoteOnEvent(62, 1),
    );

    expect(keys.channel('input').added, isTrue);
    expect(keys.channel(const SynthChannelEntity.part('p1').id).added, isTrue);
  });
}
