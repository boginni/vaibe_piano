class AudioOutputEntity {
  const AudioOutputEntity({required this.id, required this.name});

  // Only valid until the outputs are listed again; match by name.
  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is AudioOutputEntity && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
