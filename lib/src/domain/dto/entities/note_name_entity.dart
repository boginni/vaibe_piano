class NoteNameEntity {
  const NoteNameEntity(this.note);

  final int note;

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

  int get octave => note ~/ 12 - 1;

  String get letter => '${_letters[note % 12]}$octave';

  static const _naturals = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];

  String named(List<String> naturals) => '${pitchName(naturals)}$octave';

  String pitchName(List<String> naturals) {
    final pitch = note % 12;
    final sharp = _letters[pitch].endsWith('♯') ? '♯' : '';

    return '${naturals[_naturals[pitch]]}$sharp';
  }
}
