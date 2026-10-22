/// A sound card or other device the app can play through.
class AudioOutput {
  const AudioOutput({required this.id, required this.name});

  /// Identifier of the device, opaque to the domain layer. Only valid until
  /// the outputs are listed again.
  final int id;
  final String name;

  @override
  bool operator ==(Object other) => other is AudioOutput && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
