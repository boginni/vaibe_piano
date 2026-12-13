final class BlankSheetLimitsEntity {
  const BlankSheetLimitsEntity({
    this.silentBarsBeforeStopping = 2,
    this.barsAheadOfCursor = 2,
    this.barsPerPage = 32,
    this.quartersBetweenDots = 1 / 32,
    this.centsBetweenDots = 3,
  });

  final int silentBarsBeforeStopping;
  final int barsAheadOfCursor;

  /// The sheet starts over after these, so laying it out and drawing on it
  /// never grow with how long one plays.
  final int barsPerPage;

  /// A dot closer than both to the last of its note adds nothing to see.
  final double quartersBetweenDots;
  final double centsBetweenDots;
}
