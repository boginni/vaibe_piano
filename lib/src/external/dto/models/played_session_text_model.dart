import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/blank_sheet/played_session_entity.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/note_name.dart';

/// The session as plain English text, in letters, to read or paste into a
/// chat.
abstract final class PlayedSessionTextModel {
  static const _letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];

  static String fileName(
    PlayedSessionEntity session, {
    required DateTime writtenAt,
  }) {
    final words = session.title
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final title = words.isEmpty
        ? 'session'
        : words.substring(0, words.length.clamp(0, 40));

    String two(int number) => number.toString().padLeft(2, '0');

    return '$title-'
        '${writtenAt.year}${two(writtenAt.month)}${two(writtenAt.day)}-'
        '${two(writtenAt.hour)}${two(writtenAt.minute)}'
        '${two(writtenAt.second)}.txt';
  }

  static String toText(PlayedSessionEntity session) {
    final buffer = StringBuffer()
      ..writeln('Vaibe Piano, ${session.title}')
      ..writeln(
        '${session.description} '
        'Times are in quarter notes from the start.',
      );

    if (session.expected.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln(
          'Notes of the song to play (start-end: note), '
          '${session.expected.length}:',
        );

      _writeNotes(buffer, session.expected);
    }

    buffer
      ..writeln()
      ..writeln('Notes played (start-end: note), ${session.notes.length}:');

    _writeNotes(buffer, session.notes);
    buffer
      ..writeln()
      ..writeln(
        'Pitches heard by the microphone, each reading '
        '(time: note cents frequency, strongest first), '
        '${session.heard.length}:',
      );
    for (final reading in session.heard) {
      buffer.writeln(
        '${_beatText(reading.quarters)}: ${reading.pitches.map(_pitchText).join(', ')}',
      );
    }

    return buffer.toString();
  }

  static void _writeNotes(StringBuffer buffer, List<PlayedNoteEntity> notes) {
    for (final note in notes) {
      buffer.writeln(
        '${_beatText(note.start)}-${_beatText(note.end)}: '
        '${NoteName.named(note.note, _letters)}',
      );
    }
  }

  static String _beatText(double beats) => beats.toStringAsFixed(3);

  static String _pitchText(HeardPitchEntity pitch) {
    final cents = pitch.cents.round();

    return '${NoteName.named(pitch.note, _letters)} '
        '${cents >= 0 ? '+' : ''}$cents '
        '${pitch.frequency.toStringAsFixed(1)} Hz';
  }
}
