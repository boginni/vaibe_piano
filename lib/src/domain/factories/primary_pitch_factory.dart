abstract interface class PrimaryPitchFactory {
  /// Returns the index in [pitches] of the one the player means.
  int primaryPitch(
    List<double> pitches, {
    required Set<int> expectedNotes,
    double? recentPitch,
  });
}
