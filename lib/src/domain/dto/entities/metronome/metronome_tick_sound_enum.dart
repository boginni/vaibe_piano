enum MetronomeTickSoundEnum {
  click,
  woodblock,
  cowbell,
  hiHat,
  drumKit(stepsPerBeat: 2);

  const MetronomeTickSoundEnum({this.stepsPerBeat = 1});

  final int stepsPerBeat;
}
