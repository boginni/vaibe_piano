import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/blank_sheet/blank_sheet_limits_entity.dart';
import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/blank_sheet/played_session_entity.dart';
import '../../../domain/repositories/session_export_repository.dart';
import '../../../domain/repositories/sheet_writing_repository.dart';
import 'blank_sheet_cursor_store.dart';
import 'blank_sheet_store.dart';
import '../../../domain/dto/entities/blank_sheet/records/heard_pitches_record.dart';

class BlankSheetController {
  const BlankSheetController(
    this.repository,
    this.exportRepository, {
    required this.store,
    required this.cursor,
    required this.scoreView,
    this.limits = const BlankSheetLimitsEntity(),
  });

  final SheetWritingRepository repository;
  final SessionExportRepository exportRepository;
  final BlankSheetStore store;
  final BlankSheetCursorStore cursor;
  final ScoreViewController scoreView;
  final BlankSheetLimitsEntity limits;

  void open(
    InstrumentViewEnum instrument, {
    required int bpm,
    required int beatsPerBar,
  }) {
    store
      ..instrument = instrument
      ..bpm = bpm
      ..beatsPerBar = beatsPerBar;
    clear();
  }

  void setOptions({required bool notes, required bool dots}) {
    store
      ..writeNotes = notes
      ..drawDots = dots;
  }

  /// Takes the tempo for the next sheet started, unless it has begun.
  void setTempo({required int bpm, required int beatsPerBar}) {
    final isSameTempo = bpm == store.bpm && beatsPerBar == store.beatsPerBar;

    if (store.started || isSameTempo) {
      return;
    }

    open(store.instrument, bpm: bpm, beatsPerBar: beatsPerBar);
  }

  void clear() {
    _newPage();

    store.played.clear();
    store.heard.clear();
    store
      ..running = false
      ..started = false
      ..exported = null
      ..failure = null;

    cursor.update(quarters: 0, playing: false);
  }

  void _newPage() {
    final score = repository.withBars(
      repository.blank(store.instrument, beatsPerBar: store.beatsPerBar),
      limits.barsAheadOfCursor,
    );

    store
      ..score = score
      ..lastEnd = 0;

    store.struck.clear();

    store.ended.clear();

    store.dots.clear();
    store.traces.traces = const [];
    cursor.update(bpm: store.bpm.toDouble());
    scoreView.load(
      score,
      _timing,
      options: const ScoreViewOptionsEntity(
        fillWithBlankBars: true,
        staffSpace: 12,
      ),
    );
  }

  TimingEntity get _timing => TimingEntity(
    bpm: store.bpm.toDouble(),
    beatsPerBar: store.beatsPerBar,
    lead: 0,
    steady: true,
  );

  /// On the notes' path: only notes down, and the clock started.
  void noteOn(int note) {
    if (store.score == null || store.paused) {
      return;
    }

    if (store.running == false) {
      _startCursor();
    }

    store.struck[note] = cursor.quarters;
  }

  void noteOff(int note) {
    final noteStart = store.struck.remove(note);

    if (noteStart == null) {
      return;
    }

    final end = cursor.quarters;

    final playedNote = PlayedNoteEntity(note: note, start: noteStart, end: end);

    store.ended.add(playedNote);

    store.played.add(playedNote);
    store.lastEnd = math.max(store.lastEnd, end);
  }

  void releaseAll() {
    for (final note in [...store.struck.keys]) {
      noteOff(note);
    }
  }

  /// Pausing writes the notes held where the cursor is and stops it; nothing
  /// played reaches the sheet until it goes on, after the last note.
  void togglePause() {
    if (store.paused) {
      store.paused = false;

      return;
    }

    releaseAll();

    if (store.score case final score?) {
      _updateScore(_writeEndedNotes(score), score);
    }

    store
      ..running = false
      ..paused = true;
    cursor.update(playing: false);
  }

  void _startCursor() {
    final beat = store.started ? store.lastEnd.ceilToDouble() : 0.0;

    store
      ..lastEnd = beat
      ..running = true
      ..started = true;
    cursor.update(quarters: beat, playing: true);
  }

  /// What the microphone hears: kept for the export, and drawn.
  void heard(List<HeardPitchEntity> pitches) {
    if (store.paused) {
      return;
    }

    if (store.running && pitches.isNotEmpty) {
      store.heard.add(
        HeardPitchesRecord(quarters: cursor.quarters, pitches: pitches),
      );
    }

    sounding(pitches);
  }

  Future<void> export() async {
    store.failure = null;

    final result = await exportRepository.export(
      PlayedSessionEntity(
        title: 'blank sheet',
        description:
            'Instrument shown: ${store.instrument.name}. '
            'Tempo: ${store.bpm} BPM, ${store.beatsPerBar} beats a bar.',
        notes: [...store.played],
        heard: [...store.heard],
      ),
    );

    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }

    store.exported = result.success;
  }

  bool get canOpenExports => exportRepository.canOpenFolder;

  Future<void> openExports() async {
    store.failure = null;
    final result = await exportRepository.openFolder();

    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }
  }

  void sounding(List<HeardPitchEntity> pitches) {
    final isDrawingDots = store.running && store.drawDots;

    if (isDrawingDots == false || pitches.isEmpty) {
      return;
    }

    final quarters = cursor.quarters;

    var added = false;

    for (final pitch in pitches) {
      final cents = pitch.cents;
      final points = store.dots.putIfAbsent(pitch.note, () => []);

      if (points.lastOrNull case final lastPoint?
          when quarters - lastPoint.quarters < limits.quartersBetweenDots &&
              (cents - lastPoint.cents).abs() < limits.centsBetweenDots) {
        continue;
      }

      points.add(ScoreTracePointRecord(quarters: quarters, cents: cents));
      added = true;
    }

    if (added) {
      store.traces.traces = [
        for (final noteDots in store.dots.entries)
          ScoreTraceEntity(
            note: noteDots.key,
            part: store.score?.staves.first.part,
            points: noteDots.value,
            placement: ScoreTracePlacementEnum.pitch,
            dots: true,
          ),
      ];
    }
  }

  void advance(Duration elapsed) {
    final score = store.score;

    if (store.running == false || score == null) {
      return;
    }

    final quarters =
        cursor.quarters + elapsed.inMicroseconds / 1e6 * store.bpm / 60;

    final bar = store.beatsPerBar;
    var writtenScore = _writeEndedNotes(score);

    final isSilent = store.struck.isEmpty && store.ended.isEmpty;
    final isLongSilence =
        isSilent &&
        quarters - store.lastEnd > limits.silentBarsBeforeStopping * bar;

    if (isLongSilence) {
      _updateScore(writtenScore, score);
      store.running = false;
      cursor.update(playing: false);

      return;
    }

    final isPageFull = quarters >= limits.barsPerPage * bar;

    if (isPageFull && isSilent) {
      _newPage();
      cursor.update(quarters: 0);

      return;
    }

    writtenScore = repository.withBars(
      writtenScore,
      (quarters / bar).floor() + limits.barsAheadOfCursor,
    );

    _updateScore(writtenScore, score);
    cursor.update(quarters: quarters);
  }

  ScoreEntity _writeEndedNotes(ScoreEntity score) {
    if (store.ended.isEmpty) {
      return score;
    }

    if (store.writeNotes == false) {
      store.ended.clear();

      return score;
    }

    final grid = store.grid;

    double round(double quarters) => (quarters / grid).round() * grid;
    final held = {
      for (final noteStart in store.struck.values) round(noteStart),
    };

    final chords = <double, List<PlayedNoteEntity>>{};

    for (final playedNote in store.ended) {
      chords.putIfAbsent(round(playedNote.start), () => []).add(playedNote);
    }

    final ready =
        chords.keys
            .where((chordStart) => held.contains(chordStart) == false)
            .toList()
          ..sort();

    if (ready.isEmpty) {
      return score;
    }

    final laterNotes = [
      for (final struckNote in store.struck.entries)
        PlayedNoteEntity(
          note: struckNote.key,
          start: struckNote.value,
          end: struckNote.value,
        ),

      ...store.ended,
    ];
    var writtenScore = score;

    for (final chordStart in ready) {
      writtenScore = repository.write(
        writtenScore,
        chords[chordStart]!,
        grid: grid,
        laterNotes: laterNotes
            .where((laterNote) => round(laterNote.start) > chordStart)
            .toList(),
      );
      store.ended.removeWhere(
        (playedNote) => round(playedNote.start) == chordStart,
      );
    }

    return writtenScore;
  }

  void _updateScore(ScoreEntity writtenScore, ScoreEntity was) {
    if (identical(writtenScore, was)) {
      return;
    }

    store.score = writtenScore;
    scoreView.update(writtenScore);
  }
}
