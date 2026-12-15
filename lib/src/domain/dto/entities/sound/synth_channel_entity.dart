import '../devices/audio_output_target_enum.dart';

final class SynthChannelEntity {
  const SynthChannelEntity._(this.id, this.part);

  const SynthChannelEntity.part(String part) : this._('part:$part', part);

  static const input = SynthChannelEntity._('input', null);

  /// Where a SoundFont not added yet is heard.
  static const preview = SynthChannelEntity._('preview', null);

  final String id;

  final String? part;

  AudioOutputTargetEnum get output => part == null
      ? AudioOutputTargetEnum.mySound
      : AudioOutputTargetEnum.playback;

  @override
  bool operator ==(Object other) =>
      other is SynthChannelEntity && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'SynthChannelEntity($id)';
}
