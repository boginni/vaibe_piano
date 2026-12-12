enum SoundFamilyEnum {
  piano,
  chromaticPercussion,
  organ,
  guitar,
  bass,
  strings,
  ensemble,
  brass,
  reed,
  pipe,
  synthLead,
  synthPad,
  synthEffects,
  ethnic,
  percussive,
  soundEffects,
  drumKits,
  bank,
  builtIn;

  factory SoundFamilyEnum.ofProgram(int program) => values[program ~/ 8];
}
