enum MetronomeSound {
  click,
  woodblock,
  cowbell,
  hiHat,
  drumKit(stepsPerBeat: 2);

  const MetronomeSound({this.stepsPerBeat = 1});

  final int stepsPerBeat;
}
