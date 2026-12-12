enum DayPartEnum {
  morning,
  afternoon,
  evening;

  static DayPartEnum at(DateTime time) => switch (time.hour) {
    >= 5 && < 12 => morning,
    >= 12 && < 18 => afternoon,
    _ => evening,
  };
}
