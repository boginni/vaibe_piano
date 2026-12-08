// A line through the synth with its own sound, controls, sustain and notes
// sounding: what the player plays, and each instrument of the song. The same
// note on two channels sounds twice, each its own way.
final class SynthChannelEntity {
  const SynthChannelEntity._(this.id, this.part);

  const SynthChannelEntity.part(String part) : this._('part:$part', part);

  static const input = SynthChannelEntity._('input', null);

  final String id;

  // The song's part it plays; null for the player's.
  final String? part;

  @override
  bool operator ==(Object other) =>
      other is SynthChannelEntity && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'SynthChannelEntity($id)';
}
