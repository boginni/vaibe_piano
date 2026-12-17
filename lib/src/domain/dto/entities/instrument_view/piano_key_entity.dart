class PianoKeyEntity {
  const PianoKeyEntity(this.note);

  static const int lowest = 21;
  static const int highest = 108;

  final int note;

  bool get isOnPiano => note >= lowest && note <= highest;

  bool get isBlack => const {1, 3, 6, 8, 10}.contains(note % 12);

  static final List<int> whiteNotes = List.generate(
    highest - lowest + 1,
    (index) => lowest + index,
  ).where((note) => PianoKeyEntity(note).isBlack == false).toList();

  /// A black key's neighbours: the white key under it and the one over it.
  int get whiteAtOrBelow => isBlack ? note - 1 : note;

  int get whiteAtOrAbove => isBlack ? note + 1 : note;
}
