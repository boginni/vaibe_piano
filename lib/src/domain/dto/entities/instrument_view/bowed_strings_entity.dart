final class BowedStringsEntity {
  const BowedStringsEntity({
    required this.openStrings,
    required this.scaleLength,
    required this.boardLength,
    required this.boardAtNut,
    required this.boardAtEnd,
    required this.spreadAtNut,
    required this.spreadAtBridge,
  });

  static const violin = BowedStringsEntity(
    openStrings: [55, 62, 69, 76],
    scaleLength: 328,
    boardLength: 270,
    boardAtNut: 24,
    boardAtEnd: 42,
    spreadAtNut: 16.5,
    spreadAtBridge: 34,
  );

  static const viola = BowedStringsEntity(
    openStrings: [48, 55, 62, 69],
    scaleLength: 380,
    boardLength: 313,
    boardAtNut: 28,
    boardAtEnd: 49,
    spreadAtNut: 19,
    spreadAtBridge: 39.5,
  );

  double get sizeToViolin => boardAtEnd / violin.boardAtEnd;

  final List<int> openStrings;
  final double scaleLength;
  final double boardLength;
  final double boardAtNut;
  final double boardAtEnd;
  final double spreadAtNut;
  final double spreadAtBridge;
}
