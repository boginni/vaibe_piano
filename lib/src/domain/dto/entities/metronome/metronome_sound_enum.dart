enum MetronomeSoundEnum {
  click,
  woodblock,
  cowbell,
  hiHat,
  drumKit(stepsPerBeat: 2);

  const MetronomeSoundEnum({this.stepsPerBeat = 1});

  final int stepsPerBeat;
}
