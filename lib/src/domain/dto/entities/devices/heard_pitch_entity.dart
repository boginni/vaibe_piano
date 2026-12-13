import 'dart:math' as math;

class HeardPitchEntity {
  const HeardPitchEntity({required this.frequency, this.strength = 1})
    : assert(frequency > 0, 'Only a frequency above 0 has a note');

  factory HeardPitchEntity.ofNote(int note) => HeardPitchEntity(
    frequency: 440 * math.pow(2, (note - 69) / 12).toDouble(),
  );

  final double frequency;
  final double strength;

  double get exactNote => 69 + 12 * math.log(frequency / 440) / math.ln2;

  int get note => exactNote.round();

  double get cents => (exactNote - note) * 100;
}
