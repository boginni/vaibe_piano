# metronome

Keeps the beat. It knows nothing of the app it is in and makes no sound: a callback
says when each tick falls, and what is heard then is the caller's.

```dart
final metronome = Metronome();
const tempo = MetronomeTempo(bpm: 96, beatsPerBar: 3, ticksPerBeat: 2);

void click(MetronomeTick tick) => play(tick.isDownbeat ? high : low);

// Waits three beats, then goes on: true, or false when it was stopped.
if (await metronome.countIn(tempo, beats: 3, onTick: click)) {
  startTheSong();
}

metronome.start(tempo, onTick: click); // ticks until stopped
metronome.update(tempo.copyWith(bpm: 120));
metronome.stop();

// For something with its own clock: the ticks from one place to another.
MetronomeTick.between(tempo, from: 3.9, to: 4.1).forEach(click);

TempoNameEnum.of(96); // TempoNameEnum.andante
```
