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
  builtIn;

  // General MIDI groups its 128 programs in families of eight.
  factory SoundFamilyEnum.ofProgram(int program) => values[program ~/ 8];
}
