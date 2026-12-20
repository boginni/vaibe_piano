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

  final int barsPerPage;

  final double quartersBetweenDots;
  final double centsBetweenDots;
}
