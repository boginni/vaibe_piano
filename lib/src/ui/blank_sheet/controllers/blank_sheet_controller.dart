import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/blank_sheet/played_session_entity.dart';
import '../../../domain/repositories/session_export_repository.dart';
import '../../../domain/repositories/sheet_writing_repository.dart';
import 'blank_sheet_cursor_store.dart';
import 'blank_sheet_store.dart';

class BlankSheetController {
  const BlankSheetController(
    this.repository,
    this.exportRepository, {
    required this.store,
    required this.cursor,
    required this.scoreView,
  });

  final SheetWritingRepository repository;
  final SessionExportRepository exportRepository;
  final BlankSheetStore store;
  final BlankSheetCursorStore cursor;
  final ScoreViewController scoreView;

  // Bars of silence before the cursor stops; bars laid out ahead of it; and
  // the bars of a page, after which the sheet starts over, so laying it out
  // and drawing on it never grow with how long one plays.
  static const _silentBars = 2;
  static const _aheadBars = 2;
  static const _pageBars = 32;

  // A dot closer than this to the last of its note, in quarters and cents,
  // adds nothing to see.
  static const _dotQuarters = 1 / 32;
  static const _dotCents = 3.0;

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

  // Takes the tempo for the next sheet started, unless it has begun.
  void setTempo({required int bpm, required int beatsPerBar}) {
    if (store.started ||
        (bpm == store.bpm && beatsPerBar == store.beatsPerBar)) {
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
      _aheadBars,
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

  // On the notes' path: only notes down, and the clock started.
  void noteOn(int note) {
    if (store.score == null || store.paused) {
      return;
    }
    if (!store.running) {
      _start();
    }
    store.struck[note] = cursor.quarters;
  }

  void noteOff(int note) {
    final at = store.struck.remove(note);
    if (at == null) {
      return;
    }
    final end = cursor.quarters;
    final played = PlayedNoteEntity(note: note, start: at, end: end);
    store.ended.add(played);
    store.played.add(played);
    store.lastEnd = math.max(store.lastEnd, end);
  }

  // Lets every note held go, where the cursor is.
  void releaseAll() {
    for (final note in [...store.struck.keys]) {
      noteOff(note);
    }
  }

  // Pausing writes the notes held where the cursor is and stops it; nothing
  // played reaches the sheet until it goes on, after the last note.
  void togglePause() {
    if (store.paused) {
      store.paused = false;
      return;
    }
    releaseAll();
    if (store.score case final score?) {
      _update(_flush(score), score);
    }
    store
      ..running = false
      ..paused = true;
    cursor.update(playing: false);
  }

  void _start() {
    final beat = store.started ? store.lastEnd.ceilToDouble() : 0.0;
    store
      ..lastEnd = beat
      ..running = true
      ..started = true;
    cursor.update(quarters: beat, playing: true);
  }

  // What the microphone hears: kept for the export, and drawn.
  void heard(List<HeardPitchEntity> pitches) {
    if (store.paused) {
      return;
    }
    if (store.running && pitches.isNotEmpty) {
      store.heard.add((cursor.quarters, pitches));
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

  Future<void> openExports() async {
    store.failure = null;
    final result = await exportRepository.openFolder();
    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }
  }

  // Each pitch sounding, from whatever input, a dot where the cursor is.
  void sounding(List<HeardPitchEntity> pitches) {
    if (!store.running || !store.drawDots || pitches.isEmpty) {
      return;
    }
    final at = cursor.quarters;
    var added = false;
    for (final pitch in pitches) {
      final midi = 69 + 12 * math.log(pitch.frequency / 440) / math.ln2;
      final note = midi.round();
      final cents = (midi - note) * 100;
      final points = store.dots.putIfAbsent(note, () => []);
      if (points.lastOrNull case (final q, final c)
          when at - q < _dotQuarters && (cents - c).abs() < _dotCents) {
        continue;
      }
      points.add((at, cents));
      added = true;
    }
    if (added) {
      store.traces.traces = [
        for (final MapEntry(:key, :value) in store.dots.entries)
          ScoreTraceEntity(
            note: key,
            part: store.score?.staves.first.part,
            points: value,
            placement: ScoreTracePlacementEnum.pitch,
            dots: true,
          ),
      ];
    }
  }

  void advance(Duration by) {
    final score = store.score;
    if (!store.running || score == null) {
      return;
    }
    final at = cursor.quarters + by.inMicroseconds / 1e6 * store.bpm / 60;
    final bar = store.beatsPerBar;
    var written = _flush(score);
    if (store.struck.isEmpty &&
        store.ended.isEmpty &&
        at - store.lastEnd > _silentBars * bar) {
      _update(written, score);
      store.running = false;
      cursor.update(playing: false);
      return;
    }
    if (at >= _pageBars * bar && store.struck.isEmpty && store.ended.isEmpty) {
      _newPage();
      cursor.update(quarters: 0);
      return;
    }
    written = repository.withBars(written, (at / bar).floor() + _aheadBars);
    _update(written, score);
    cursor.update(quarters: at);
  }

  // Writes the chords whose notes have all been let go.
  ScoreEntity _flush(ScoreEntity score) {
    if (store.ended.isEmpty) {
      return score;
    }
    if (!store.writeNotes) {
      store.ended.clear();
      return score;
    }
    final grid = store.grid;
    double round(double q) => (q / grid).round() * grid;
    final held = {for (final at in store.struck.values) round(at)};
    final chords = <double, List<PlayedNoteEntity>>{};
    for (final played in store.ended) {
      chords.putIfAbsent(round(played.start), () => []).add(played);
    }
    final ready = [
      for (final at in chords.keys)
        if (!held.contains(at)) at,
    ]..sort();
    if (ready.isEmpty) {
      return score;
    }
    final later = [
      for (final MapEntry(:key, :value) in store.struck.entries)
        PlayedNoteEntity(note: key, start: value, end: value),
      ...store.ended,
    ];
    var written = score;
    for (final at in ready) {
      written = repository.write(
        written,
        chords[at]!,
        grid: grid,
        later: [
          for (final next in later)
            if (round(next.start) > at) next,
        ],
      );
      store.ended.removeWhere((played) => round(played.start) == at);
    }
    return written;
  }

  void _update(ScoreEntity written, ScoreEntity was) {
    if (identical(written, was)) {
      return;
    }
    store.score = written;
    scoreView.update(written);
  }
}
