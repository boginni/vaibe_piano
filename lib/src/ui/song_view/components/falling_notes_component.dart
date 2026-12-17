import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/piano_span_entity.dart';
import '../../../domain/dto/entities/note_name_entity.dart';
import '../../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../../domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import '../../../domain/dto/entities/instrument_view/violin_position_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../instrument_view/piano/components/piano_key_layout.dart';
import '../../play_along/controllers/play_along_cursor_store.dart';
import '../../play_along/controllers/play_along_store.dart';
import 'records/falling_note_record.dart';
import 'falling_notes_widget.dart';
import '../../shell/controllers/note_trail_store.dart';
import '../../../domain/dto/entities/play_along/records/note_start_record.dart';
import 'records/note_lane_record.dart';

class FallingNotesComponent extends StatelessWidget {
  const FallingNotesComponent({
    super.key,
    required this.trail,
    required this.cursor,
    required this.strings,
    required this.noteNames,
    required this.label,
    required this.pianoSpan,
    this.hiddenParts = const {},
    this.song,
    this.ahead = 8,
    this.behind = 4,
  });

  final double ahead;
  final double behind;

  final NoteTrailStore trail;
  final PlayAlongCursorStore cursor;

  /// The bowed instrument whose strings are the lanes; the piano's keys when
  /// null.
  final BowedStringsEntity? strings;

  bool get violin => strings != null;
  final List<String> noteNames;
  final LaneLabelEnum label;
  final PlayAlongStoreSuccessState? song;

  /// The piano's keys shown at a width: the lanes are theirs.
  final PianoSpanEntity Function(double width) pianoSpan;

  /// The song's instruments left off the song view.
  final Set<String> hiddenParts;

  double get _aheadHere => violin ? ahead / 2 : ahead;
  double get _behindHere => violin ? behind / 2 : behind;

  @override
  Widget build(BuildContext context) {
    final colors = context.instrumentColors;

    final primary = context.colorScheme.primary;

    final secondary = context.colorScheme.secondary;
    final badge = context.colorScheme.surfaceContainerHighest;
    final onBadge = context.colorScheme.onSurface;
    final song = this.song;

    if (song == null) {
      return FallingNotesWidget(
        rising: true,
        markers: violin,
        window: _behindHere,
        wake: trail,
        idle: () => trail.still(_behindHere),
        now: () => trail.now,
        notes: () => [
          for (final playedNote in trail.notes)
            FallingNoteRecord(
              note: playedNote.note,
              start: playedNote.start,
              end: playedNote.end,
              color: primary,
              label: _noteLabel(playedNote.note),
            ),
        ],
        lane: violin ? _violinLane : _pianoLane,
        guides: violin ? _violinGuides : _pianoGuides,
        badge: badge,
        onBadge: onBadge,
      );
    }

    final index = {
      for (var i = 0; i < song.song.instruments.length; i++)
        song.song.instruments[i].part: i,
    };

    final error = context.colorScheme.error;

    Color color(PlayAlongNoteEntity note) {
      final isInInstrumentColor =
          song.listening || song.parts.contains(note.part) == false;

      if (isInInstrumentColor) {
        return colors.ofHand(index[note.part] ?? 0, note.hand);
      }

      if (song.live.missed.contains(
        NoteStartRecord(start: note.start, note: note.note),
      )) {
        return error;
      }

      final isLeftHandOnly = note.left && note.right == false;

      return isLeftHandOnly ? secondary : primary;
    }

    return FallingNotesWidget(
      markers: violin,
      window: _aheadHere,
      now: () => cursor.quarters,
      notes: () {
        final now = cursor.quarters;

        bool isFallingInView(PlayAlongNoteEntity note) {
          final isInWindow = note.end > now && note.start < now + _aheadHere;
          final isShown =
              note.percussion == false &&
              hiddenParts.contains(note.part) == false;

          return isInWindow && isShown;
        }

        final notesInView = song.notes.where(isFallingInView);

        return [
          for (final note in notesInView)
            FallingNoteRecord(
              note: note.note,
              start: note.start,
              end: note.end,
              color: color(note),
              faded: !song.parts.contains(note.part),
              label: _noteLabel(note.note),
            ),
        ];
      },
      lane: violin ? _violinLane : _pianoLane,
      guides: violin ? _violinGuides : _pianoGuides,
      badge: badge,
      onBadge: onBadge,
    );
  }

  String? _noteLabel(int note) => switch (label) {
    LaneLabelEnum.note => NoteNameEntity(note).named(noteNames),
    LaneLabelEnum.finger when violin => ViolinPositionEntity.of(
      note,
      strings: strings!,
    )?.label,
    LaneLabelEnum.finger => null,
  };

  NoteLaneRecord? _pianoLane(int note, double width) {
    final span = pianoSpan(width);

    if (span.contains(note) == false) {
      return null;
    }

    final keyRect = PianoKeyLayout(Size(width, 1), span: span).keyRect(note);

    return NoteLaneRecord(left: keyRect.left, width: keyRect.width);
  }

  List<double> _pianoGuides(double width) {
    final keys = PianoKeyLayout(Size(width, 1), span: pianoSpan(width));

    final octaveNotes = keys.whiteNotes.where((note) => note % 12 == 0);

    return [for (final note in octaveNotes) keys.whiteRect(note).left];
  }

  NoteLaneRecord? _violinLane(int note, double width) {
    final position = ViolinPositionEntity.of(note, strings: strings!);

    if (position == null) {
      return null;
    }

    final lane = width / 4;

    return NoteLaneRecord(left: lane * position.string, width: lane);
  }

  static List<double> _violinGuides(double width) => [
    for (var string = 0; string < 4; string++) width / 4 * (string + 0.5),
  ];
}
