abstract final class PianoRange {
  static const int lowest = 21;
  static const int highest = 108;

  static bool contains(int note) => note >= lowest && note <= highest;

  static bool isBlack(int note) => const {1, 3, 6, 8, 10}.contains(note % 12);
}
