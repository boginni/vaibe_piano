// A bowed string instrument's fingerboard: its open strings, low to high,
// and its sizes in millimetres (string length nut to bridge, board length,
// board and string spread at the nut and at the far end).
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

  // G3 D4 A4 E5, a full-size violin.
  static const violin = BowedStringsEntity(
    openStrings: [55, 62, 69, 76],
    scaleLength: 328,
    boardLength: 270,
    boardAtNut: 24,
    boardAtEnd: 42,
    spreadAtNut: 16.5,
    spreadAtBridge: 34,
  );

  // C3 G3 D4 A4: a violin 16% larger every way, so it is told apart at
  // a glance (a real 16-inch viola's string is about 13% longer).
  static const viola = BowedStringsEntity(
    openStrings: [48, 55, 62, 69],
    scaleLength: 380,
    boardLength: 313,
    boardAtNut: 28,
    boardAtEnd: 49,
    spreadAtNut: 19,
    spreadAtBridge: 39.5,
  );

  // How much larger than the violin it is drawn.
  double get sizeToViolin => boardAtEnd / violin.boardAtEnd;

  final List<int> openStrings;
  final double scaleLength;
  final double boardLength;
  final double boardAtNut;
  final double boardAtEnd;
  final double spreadAtNut;
  final double spreadAtBridge;
}
