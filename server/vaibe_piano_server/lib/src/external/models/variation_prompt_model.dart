import 'dart:convert';

import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import 'claude_ask_model.dart';

class VariationPromptModel {
  const VariationPromptModel(this.ask);

  static const maxNotes = 4000;

  static const _system = '''
You arrange piano music for students. You are given a piece as a list of notes and asked for a simpler or a harder version of the same piece.

Always keep: the same length and number of bars, the time and the key, the melody recognizable in the right hand, and the harmony.

Simpler: fewer notes at once, longer and plainer rhythms, smaller leaps, chords cut to one or two notes, the left hand on roots or a simple pattern, no fast runs.

Harder: fuller chords, more movement in the left hand (broken chords, octaves), passing and neighbour notes, ornaments written out, quicker rhythms where the music allows. It must still be playable by two hands: each hand spans at most a ninth and plays at most 5 notes at once.

Every note is on the piano (MIDI 21 to 108), starts and lasts a multiple of 0.25 quarter notes, and is given to the hand that plays it: the right hand mostly at or above middle C, the left mostly below.

Answer with every note of the new version, in the JSON format given.''';

  static const _answerSchema = {
    'type': 'object',
    'properties': {
      'notes': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'start': {'type': 'number'},
            'length': {'type': 'number'},
            'pitch': {'type': 'integer'},
            'hand': {
              'type': 'string',
              'enum': ['right', 'left'],
            },
          },
          'required': ['start', 'length', 'pitch', 'hand'],
          'additionalProperties': false,
        },
      },
    },
    'required': ['notes'],
    'additionalProperties': false,
  };

  final VariationAskEntity ask;

  bool get isValid {
    final hasNotes = ask.notes.isNotEmpty && ask.notes.length <= maxNotes;
    final hasMeter = ask.beatsPerBar >= 1 && ask.beatsPerBar <= 16;

    return hasNotes && hasMeter && ask.notes.every((note) => note.isPlayable);
  }

  String get prompt {
    final keyName = ask.sharps < 0
        ? '${-ask.sharps} flats'
        : '${ask.sharps} sharps';
    final buffer = StringBuffer()
      ..writeln('Title: ${ask.title}')
      ..writeln('Time: ${ask.beatsPerBar} quarter-note beats per bar')
      ..writeln('Key: $keyName')
      ..writeln('Make it ${ask.direction.name}.')
      ..writeln()
      ..writeln(
        'NOTES, one per line: start, length (both in quarter notes from the '
        "song's start), pitch (MIDI, 60 = C4), hand (R or L)",
      );

    for (final note in ask.notes) {
      final hand = note.hand == SongHandEnum.right ? 'R' : 'L';

      buffer.writeln(
        '${note.startQuarters} ${note.lengthQuarters} ${note.pitch} $hand',
      );
    }

    return buffer.toString();
  }

  ClaudeAskModel claudeAsk({required int maxTokens}) => ClaudeAskModel(
    system: _system,
    prompt: prompt,
    maxTokens: maxTokens,
    effort: 'high',
    answerSchema: _answerSchema,
  );

  static List<SongNoteEntity> notesOf(String answer) {
    final answerJson = jsonDecode(answer) as Map<String, dynamic>;
    final notes = [
      for (final noteJson in answerJson['notes'] as List)
        SongNoteEntity.fromJson(noteJson as Map<String, dynamic>),
    ];

    return notes.where((note) => note.isPlayable).toList();
  }
}
