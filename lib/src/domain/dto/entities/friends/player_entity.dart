/// What other players may see of an account. Never the email.
class PlayerEntity {
  const PlayerEntity({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is PlayerEntity && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
