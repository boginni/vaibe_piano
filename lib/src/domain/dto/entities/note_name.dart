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

  static const _naturals = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];

  static String named(int note, List<String> naturals) =>
      '${pitchName(note, naturals)}${octave(note)}';

  static String pitchName(int note, List<String> naturals) {
    final pitch = note % 12;
    final sharp = _letters[pitch].endsWith('♯') ? '♯' : '';

    return '${naturals[_naturals[pitch]]}$sharp';
  }
}
