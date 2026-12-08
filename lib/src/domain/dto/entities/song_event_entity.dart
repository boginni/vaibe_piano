import 'midi_event.dart';

// What the song plays itself (listening, the other hand): an event of the
// instrument of `part`.
class SongEventEntity {
  const SongEventEntity(this.part, this.event);

  final String part;
  final MidiEvent event;

  @override
  bool operator ==(Object other) =>
      other is SongEventEntity && other.part == part && other.event == event;

  @override
  int get hashCode => Object.hash(part, event);

  @override
  String toString() => 'SongEventEntity($part, $event)';
}
