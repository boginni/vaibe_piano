abstract final class NoteName {
  static const _letters = [
    'C',
    'C♯',
    'D',
    'D♯',
    'E',
    'F',
    'F♯',
    'G',
    'G♯',
    'A',
    'A♯',
    'B',
  ];

  static int octave(int note) => note ~/ 12 - 1;

  static String letter(int note) => '${_letters[note % 12]}${octave(note)}';
}
