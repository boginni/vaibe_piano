import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/piano_range.dart';
import '../../../domain/dto/entities/note_name.dart';
import '../../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../../domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import '../../../domain/dto/entities/instrument_view/violin_position.dart';
import '../../app/extensions/context_extensions.dart';
import '../../devices/components/microphone_tuner_component.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/microphone_tuner_store.dart';
import '../../instrument_view/piano/components/piano_key_layout.dart';
import '../../play_along/controllers/play_along_cursor_store.dart';
import '../../play_along/controllers/play_along_store.dart';
import 'falling_notes_widget.dart';
import '../../shell/controllers/note_trail_store.dart';

class NoteLanesComponent extends StatelessWidget {
  const NoteLanesComponent({
    super.key,
    required this.trail,
    required this.cursor,
    required this.microphoneStore,
    required this.tunerStore,
    required this.strings,
    required this.noteNames,
    required this.label,
    this.song,
    this.ahead = 8,
    this.behind = 4,
  });

  final double ahead;
  final double behind;

  final NoteTrailStore trail;
  final PlayAlongCursorStore cursor;
  final MicrophoneInputStore microphoneStore;
  final MicrophoneTunerStore tunerStore;
  // The bowed instrument whose strings are the lanes; the piano's keys when
  // null.
  final BowedStringsEntity? strings;

  bool get violin => strings != null;
  final List<String> noteNames;
  final LaneLabelEnum label;
  final PlayAlongStoreReadyState? song;

  double get _aheadHere => violin ? ahead / 2 : ahead;
  double get _behindHere => violin ? behind / 2 : behind;

  @override
  Widget build(BuildContext context) {
    final lanes = _lanes(context);
    if (!violin) {
      return lanes;
    }
    return ListenableBuilder(
      listenable: microphoneStore,
      builder: (context, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: lanes),
          if (microphoneStore.listening)
            ListenableBuilder(
              listenable: tunerStore,
              builder: (context, child) => MicrophoneTunerComponent(
                pitches: tunerStore.pitches,
                noteNames: noteNames,
                compact: true,
              ),
            ),
        ],
      ),
    );
  }

  Widget _lanes(BuildContext context) {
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
          for (final entry in trail.notes)
            FallingNoteSpan(
              note: entry.note,
              start: entry.start,
              end: entry.end,
              color: primary,
              label: _label(entry.note),
            ),
        ],
        lane: violin ? _violinLane : _pianoLane,
        guides: violin ? _violinGuides : _pianoGuides,
        badge: badge,
        onBadge: onBadge,
      );
    }
    final index = {
      for (final (i, instrument) in song.song.instruments.indexed)
        instrument.part: i,
    };
    final error = context.colorScheme.error;
    Color color(PlayAlongNoteEntity n) {
      if (song.listening || !song.parts.contains(n.part)) {
        return colors.of(index[n.part] ?? 0);
      }
      if (song.live.missed.contains((n.start, n.note))) {
        return error;
      }
      return n.left && !n.right ? secondary : primary;
    }

    return FallingNotesWidget(
      markers: violin,
      window: _aheadHere,
      now: () => cursor.quarters,
      notes: () {
        final now = cursor.quarters;
        return [
          for (final n in song.notes)
            if (n.end > now && n.start < now + _aheadHere)
              FallingNoteSpan(
                note: n.note,
                start: n.start,
                end: n.end,
                color: color(n),
                faded: !song.parts.contains(n.part),
                label: _label(n.note),
              ),
        ];
      },
      lane: violin ? _violinLane : _pianoLane,
      guides: violin ? _violinGuides : _pianoGuides,
      badge: badge,
      onBadge: onBadge,
    );
  }

  String? _label(int note) => switch (label) {
    LaneLabelEnum.note => NoteName.named(note, noteNames),
    LaneLabelEnum.finger when violin => ViolinPosition.of(
      note,
      strings: strings!,
    )?.label,
    LaneLabelEnum.finger => null,
  };

  static ({double left, double width})? _pianoLane(int note, double width) {
    if (!PianoRange.contains(note)) {
      return null;
    }
    final key = PianoKeyLayout(Size(width, 1)).keyRect(note);
    return (left: key.left, width: key.width);
  }

  static List<double> _pianoGuides(double width) {
    final keys = PianoKeyLayout(Size(width, 1));
    return [
      for (final note in keys.whiteNotes)
        if (note % 12 == 0) keys.whiteRect(note).left,
    ];
  }

  ({double left, double width})? _violinLane(int note, double width) {
    final position = ViolinPosition.of(note, strings: strings!);
    if (position == null) {
      return null;
    }
    final lane = width / 4;
    return (left: lane * position.string, width: lane);
  }

  static List<double> _violinGuides(double width) => [
    for (var string = 0; string < 4; string++) width / 4 * (string + 0.5),
  ];
}
