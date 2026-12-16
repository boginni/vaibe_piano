import '../midi_event.dart';
import 'note_hand_enum.dart';

class SongEventEntity {
  const SongEventEntity(
    this.part,
    this.event, {
    this.hand = NoteHandEnum.either,
  });

  final String part;
  final MidiEvent event;

  /// The hand of the note it starts.
  final NoteHandEnum hand;

  @override
  bool operator ==(Object other) =>
      other is SongEventEntity &&
      other.part == part &&
      other.event == event &&
      other.hand == hand;

  @override
  int get hashCode => Object.hash(part, event, hand);

  @override
  String toString() => 'SongEventEntity($part, $event)';
}
