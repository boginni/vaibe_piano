// A tempo's usual Italian name, by the slowest bpm it is said of.
enum TempoNameEnum {
  grave(0, 'Grave'),
  largo(40, 'Largo'),
  larghetto(60, 'Larghetto'),
  adagio(66, 'Adagio'),
  andante(76, 'Andante'),
  moderato(108, 'Moderato'),
  allegro(120, 'Allegro'),
  vivace(156, 'Vivace'),
  presto(176, 'Presto'),
  prestissimo(200, 'Prestissimo');

  const TempoNameEnum(this.from, this.label);

  final int from;
  final String label;

  static TempoNameEnum of(num bpm) =>
      values.lastWhere((name) => bpm >= name.from, orElse: () => grave);
}
