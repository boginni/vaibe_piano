import '../../domain/entities/midi_event.dart';
import '../../domain/entities/piano_control.dart';

/// Decodes the lines `aseqdump` prints, e.g.
/// ` 40:0   Note on                 0, note 36, velocity 55`.
abstract final class AseqdumpLineParser {
  static const int _sustainController = 64;
  static const Map<int, PianoControl> _controls = {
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

  /// The event on [line], or null for headers and messages we don't play.
  static MidiEvent? parse(String line) {
    final note = _note.firstMatch(line);
    if (note != null) {
      final number = int.parse(note.group(2)!);
      final velocity = int.parse(note.group(3)!);
      // Note on with zero velocity is how many keyboards send note off.
      return note.group(1) == 'off' || velocity == 0
          ? NoteOff(number)
          : NoteOn(number, velocity / 127);
    }

    final controller = _controller.firstMatch(line);
    if (controller != null) {
      final number = int.parse(controller.group(1)!);
      final value = int.parse(controller.group(2)!);
      if (number == _sustainController) {
        return SustainPedal(pressed: value >= 64);
      }
      final control = _controls[number];
      return control == null ? null : ControlChange(control, value / 127);
    }

    final pitchBend = _pitchBend.firstMatch(line);
    if (pitchBend != null) {
      // The wheel reaches one step further down (-8192) than up (8191).
      final value = int.parse(pitchBend.group(1)!);
      return PitchBend(value < 0 ? value / 8192 : value / 8191);
    }
    return null;
  }
}
