class PianoKeyEntity {
  const PianoKeyEntity(this.note);

  static const int lowest = 21;
  static const int highest = 108;

  final int note;

  bool get isOnPiano => note >= lowest && note <= highest;

  bool get isBlack => const {1, 3, 6, 8, 10}.contains(note % 12);
}
