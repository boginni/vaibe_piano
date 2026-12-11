// What shows the notes played while no song is open: the notes rising
// from the instrument, a blank sheet they are written on, or both.
enum FreePlayViewEnum {
  rising,
  sheet,
  both;

  bool get showsSheet => this != rising;

  bool get showsRising => this != sheet;
}
