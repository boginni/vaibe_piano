/// A sound the keys can play, such as a grand piano or a string section.
class Instrument {
  const Instrument({
    required this.id,
    required this.name,
    required this.family,
  });

  /// Identifier of the sound, opaque to the domain layer.
  final String id;
  final String name;

  /// The kind of instrument it is, such as "Organ" or "Brass", for grouping.
  final String family;

  @override
  bool operator ==(Object other) => other is Instrument && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
