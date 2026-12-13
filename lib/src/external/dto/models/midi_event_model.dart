import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';

class MidiEventModel {
  const MidiEventModel(this.event);

  factory MidiEventModel.fromAseqdumpLine(String line) =>
      MidiEventModel(_readLine(line));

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

  static final _note = RegExp(
    r'Note (on|off)\s+\d+, note (\d+), velocity (\d+)',
  );
  static final _controller = RegExp(
    r'Control change\s+\d+, controller (\d+), value (\d+)',
  );
  static final _program = RegExp(r'Program change\s+\d+, program (\d+)');
  static final _pitchBend = RegExp(r'Pitch bend\s+\d+, value (-?\d+)');

  static MidiEvent? _readLine(String line) {
    final note = _note.firstMatch(line);

    if (note != null) {
      return _noteEvent(
        int.parse(note.group(2)!),
        int.parse(note.group(3)!),
        on: note.group(1) == 'on',
      );
    }

    final controller = _controller.firstMatch(line);

    if (controller != null) {
      return _controlChange(
        int.parse(controller.group(1)!),
        int.parse(controller.group(2)!),
      );
    }

    final program = _program.firstMatch(line);

    if (program != null) {
      return ProgramChangeEvent(int.parse(program.group(1)!));
    }

    final pitchBend = _pitchBend.firstMatch(line);

    if (pitchBend != null) {
      return _pitchBendEvent(int.parse(pitchBend.group(1)!));
    }

    return null;
  }

  static MidiEvent? _readShortMessage(int message) {
    final status = message & 0xF0;
    final data1 = (message >> 8) & 0x7F;
    final data2 = (message >> 16) & 0x7F;

    return switch (status) {
      0x80 => _noteEvent(data1, data2, on: false),
      0x90 => _noteEvent(data1, data2, on: true),
      0xB0 => _controlChange(data1, data2),
      0xC0 => ProgramChangeEvent(data1),
      0xE0 => _pitchBendEvent((data2 << 7 | data1) - 8192),
      _ => null,
    };
  }

  static MidiEvent _noteEvent(int number, int velocity, {required bool on}) =>
      !on || velocity == 0
      ? NoteOffEvent(number)
      : NoteOnEvent(number, velocity / 127);

  static MidiEvent _controlChange(int number, int value) {
    if (number == _sustainController) {
      return SustainPedalEvent(pressed: value >= 64);
    }

    final control = _controls[number];

    return control == null
        ? ControllerChangeEvent(number, value)
        : ControlChangeEvent(control, value / 127 * control.max);
  }

  static MidiEvent _pitchBendEvent(int value) =>
      PitchBendEvent(value < 0 ? value / 8192 : value / 8191);
}
