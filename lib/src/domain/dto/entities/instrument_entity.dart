import 'instrument_family.dart';

class InstrumentEntity {
  const InstrumentEntity({
    required this.id,
    required this.name,
    required this.family,
  });

  static const synthPiano = InstrumentEntity(
    id: 'synth',
    name: 'Synth piano',
    family: InstrumentFamily.builtIn,
  );

  final String id;
  final String name;
  final InstrumentFamily family;

  @override
  bool operator ==(Object other) => other is InstrumentEntity && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
