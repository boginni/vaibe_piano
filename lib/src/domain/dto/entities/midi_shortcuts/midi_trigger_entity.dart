import 'midi_trigger_kind_enum.dart';

/// What a MIDI keyboard sends when something on it is pressed: a key, a
/// pedal or button (a controller), or a sound button (a program change, told
/// apart by its bank too).
final class MidiTriggerEntity {
  const MidiTriggerEntity.note(this.number)
    : kind = MidiTriggerKindEnum.note,
      bank = 0;

  const MidiTriggerEntity.controller(this.number)
    : kind = MidiTriggerKindEnum.controller,
      bank = 0;

  const MidiTriggerEntity.program(this.number, {this.bank = 0})
    : kind = MidiTriggerKindEnum.program;

  final MidiTriggerKindEnum kind;
  final int number;
  final int bank;

  @override
  bool operator ==(Object other) =>
      other is MidiTriggerEntity &&
      other.kind == kind &&
      other.number == number &&
      other.bank == bank;

  @override
  int get hashCode => Object.hash(kind, number, bank);

  @override
  String toString() => 'MidiTriggerEntity(${kind.name} $number, bank $bank)';
}
