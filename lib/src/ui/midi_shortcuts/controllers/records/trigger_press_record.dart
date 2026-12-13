import '../../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';

final class TriggerPressRecord {
  const TriggerPressRecord({
    required this.trigger,
    required this.isPressed,
  });

  final MidiTriggerEntity trigger;
  final bool isPressed;
}
