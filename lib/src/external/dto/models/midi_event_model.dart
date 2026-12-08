import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/sound_control_enum.dart';

// MIDI input as the app's events: from lines `aseqdump` prints (Linux), e.g.
// ` 40:0   Note on                 0, note 36, velocity 55`, or from the
// packed short messages WinMM delivers (Windows).
abstract final class MidiEventModel {
  static const int _sustainController = 64;
  static const Map<int, SoundControlEnum> _controls = {
    1: .modulation,
    71: .resonance,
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
  static final _pitchBend = RegExp(r'Pitch bend\s+\d+, value (-?\d+)');

  static MidiEvent? fromAseqdumpLine(String line) {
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

    final pitchBend = _pitchBend.firstMatch(line);
    if (pitchBend != null) {
      return _pitchBendEvent(int.parse(pitchBend.group(1)!));
    }
    return null;
  }

  // A short message packed as WinMM's MIM_DATA gives it: the status byte
  // lowest, then the two data bytes. Any channel.
  static MidiEvent? fromShortMessage(int message) {
    final status = message & 0xF0;
    final data1 = (message >> 8) & 0x7F;
    final data2 = (message >> 16) & 0x7F;
    return switch (status) {
      0x80 => _noteEvent(data1, data2, on: false),
      0x90 => _noteEvent(data1, data2, on: true),
      0xB0 => _controlChange(data1, data2),
      0xE0 => _pitchBendEvent((data2 << 7 | data1) - 8192),
      _ => null,
    };
  }

  static MidiEvent _noteEvent(int number, int velocity, {required bool on}) =>
      // Note on with zero velocity is how many keyboards send note off.
      !on || velocity == 0 ? NoteOff(number) : NoteOn(number, velocity / 127);

  static MidiEvent? _controlChange(int number, int value) {
    if (number == _sustainController) {
      return SustainPedal(pressed: value >= 64);
    }
    final control = _controls[number];
    // A knob's whole turn is the control's whole range, past 100% too.
    return control == null
        ? null
        : ControlChange(control, value / 127 * control.max);
  }

  // The wheel reaches one step further down (-8192) than up (8191).
  static MidiEvent _pitchBendEvent(int value) =>
      PitchBend(value < 0 ? value / 8192 : value / 8191);
}
