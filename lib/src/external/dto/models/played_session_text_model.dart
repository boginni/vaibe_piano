import '../../../domain/dto/entities/blank_sheet/played_session_entity.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/note_name.dart';

// The session as plain English text, in letters, to read or paste into a
// chat.
abstract final class PlayedSessionTextModel {
  static const _letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];

  static String toText(PlayedSessionEntity session) {
    final out = StringBuffer()
      ..writeln('Vaibe Piano, blank sheet')
      ..writeln(
        'Instrument shown: ${session.instrument.name}. '
        'Tempo: ${session.bpm} BPM, ${session.beatsPerBar} beats a bar. '
        'Times are in beats from the start.',
      )
      ..writeln()
      ..writeln('Notes played (start-end: note), ${session.notes.length}:');
    for (final note in session.notes) {
      out.writeln(
        '${_beat(note.start)}-${_beat(note.end)}: '
        '${NoteName.named(note.note, _letters)}',
      );
    }
    out
      ..writeln()
      ..writeln(
        'Pitches heard by the microphone, each reading '
        '(time: note cents frequency, strongest first), '
        '${session.heard.length}:',
      );
    for (final (at, pitches) in session.heard) {
      out.writeln('${_beat(at)}: ${pitches.map(_pitch).join(', ')}');
    }
    return out.toString();
  }

  static String _beat(double beats) => beats.toStringAsFixed(3);

  static String _pitch(HeardPitchEntity pitch) {
    final cents = pitch.cents.round();
    return '${NoteName.named(pitch.note, _letters)} '
        '${cents >= 0 ? '+' : ''}$cents '
        '${pitch.frequency.toStringAsFixed(1)} Hz';
  }
}
