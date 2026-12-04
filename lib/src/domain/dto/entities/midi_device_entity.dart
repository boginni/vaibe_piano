class MidiDeviceEntity {
  const MidiDeviceEntity({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) => other is MidiDeviceEntity && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
