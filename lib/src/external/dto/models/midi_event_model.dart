import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';

class MidiEventModel {
  const MidiEventModel(this.event);

  factory MidiEventModel.fromShortMessage(int message) =>
      MidiEventModel(_readShortMessage(message));

  /// Null when the message is none the app plays.
  final MidiEvent? event;

  static const int _sustainController = 64;
  static const Map<int, SoundControlEnum> _controls = {
    1: .modulation,
    71: .resonance,
    72: .release,
    73: .attack,
    74: .cutoff,
    91: .reverb,
    93: .chorus,
    94: .delay,
  };

  static MidiEvent? _readShortMessage(int message) {
    final status = message & 0xF0;
    final channel = message & 0x0F;
    final data1 = (message >> 8) & 0x7F;
    final data2 = (message >> 16) & 0x7F;

    return switch (status) {
      0x80 => _noteEvent(data1, data2, on: false),
      0x90 => _noteEvent(data1, data2, on: true),
      0xB0 => _controlChange(data1, data2, channel),
      0xC0 => ProgramChangeEvent(data1, channel: channel),
      0xE0 => _pitchBendEvent((data2 << 7 | data1) - 8192),
      _ => null,
    };
  }

  static MidiEvent _noteEvent(int number, int velocity, {required bool on}) =>
      on == false || velocity == 0
      ? NoteOffEvent(number)
      : NoteOnEvent(number, velocity / 127);

  static MidiEvent _controlChange(
    int number,
    int controllerValue,
    int channel,
  ) {
    if (number == _sustainController) {
      return SustainPedalEvent(pressed: controllerValue >= 64);
    }

    final control = _controls[number];

    return control == null
        ? ControllerChangeEvent(number, controllerValue, channel: channel)
        : ControlChangeEvent(control, controllerValue / 127 * control.max);
  }

  static MidiEvent _pitchBendEvent(int bend) =>
      PitchBendEvent(bend < 0 ? bend / 8192 : bend / 8191);
}
