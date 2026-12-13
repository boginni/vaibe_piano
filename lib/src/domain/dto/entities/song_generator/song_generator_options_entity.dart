import 'package:sheet_music/sheet_music.dart';

class SongGeneratorOptionsEntity {
  const SongGeneratorOptionsEntity({
    required this.seed,
    this.clefs = const [ClefEnum.treble, ClefEnum.bass],
    this.sharps = 0,
    this.beatsPerBar = 4,
    this.bpm = 72,
    this.shortestNote = 1,
    this.widestLeap = 2,
    this.notesAtOnce = 1,
    this.accidentals = false,
  });

  /// The same options always give the same song, so an exercise can be
  /// repeated, or given to a friend, by its options alone.
  final int seed;

  /// A staff each, top first.
  final List<ClefEnum> clefs;

  /// Flats below zero.
  final int sharps;

  final int beatsPerBar;
  final double bpm;

  /// In quarter notes.
  final double shortestNote;

  /// Between a note and the next on its staff, in steps of the scale.
  final int widestLeap;

  /// On each staff.
  final int notesAtOnce;

  final bool accidentals;
}
