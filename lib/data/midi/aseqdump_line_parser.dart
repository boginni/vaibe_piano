import '../../domain/entities/midi_event.dart';

/// Decodes the lines `aseqdump` prints, e.g.
/// ` 40:0   Note on                 0, note 36, velocity 55`.
abstract final class AseqdumpLineParser {
  static const int _sustainController = 64;

  static final _note = RegExp(
    r'Note (on|off)\s+\d+, note (\d+), velocity (\d+)',
  );
  static final _controller = RegExp(
    r'Control change\s+\d+, controller (\d+), value (\d+)',
  );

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
    if (controller != null &&
        int.parse(controller.group(1)!) == _sustainController) {
      return SustainPedal(pressed: int.parse(controller.group(2)!) >= 64);
    }
    return null;
  }
}
