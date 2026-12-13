enum FreePlayViewEnum {
  rising,
  sheet,
  both;

  bool get showsSheet => this != rising;

  bool get showsRising => this != sheet;
}
