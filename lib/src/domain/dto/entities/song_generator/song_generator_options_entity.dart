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

  final int seed;

  /// A [ClefEnum] per staff, top first.
  final List<ClefEnum> clefs;

  /// The key of the [SongGeneratorOptionsEntity]: sharps, flats below zero.
  final int sharps;

  final int beatsPerBar;
  final double bpm;

  /// The [SongGeneratorOptionsEntity]'s shortest note, in quarter notes.
  final double shortestNote;

  /// The widest leap on one of the [clefs]' staves, in scale steps.
  final int widestLeap;

  /// The notes at once on each of the [clefs]' staves.
  final int notesAtOnce;

  final bool accidentals;
}
