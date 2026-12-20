enum MidiReservedControllerEnum {
  bank(0),
  dataEntry(6),
  volume(7),
  pan(10),
  expression(11),
  bankFine(32),
  dataEntryFine(38),
  dataIncrement(96),
  dataDecrement(97),
  nonRegisteredParameterFine(98),
  nonRegisteredParameter(99),
  registeredParameterFine(100),
  registeredParameter(101);

  const MidiReservedControllerEnum(this.number);

  final int number;

  static final Set<int> _numbers = {
    for (final controller in values) controller.number,
  };

  /// QUIRK: from 120 on, MIDI controllers are channel mode messages.
  static bool isReserved(int number) =>
      number >= 120 || _numbers.contains(number);
}
