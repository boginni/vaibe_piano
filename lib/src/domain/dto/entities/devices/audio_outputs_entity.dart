import 'audio_output_entity.dart';
import 'audio_output_target_enum.dart';

/// Where each thing is heard: on the output chosen for everything (null: the
/// system's default) unless it has its own.
final class AudioOutputsEntity {
  const AudioOutputsEntity({this.everything, this.own = const {}});

  final AudioOutputEntity? everything;
  final Map<AudioOutputTargetEnum, AudioOutputEntity> own;

  AudioOutputEntity? of(AudioOutputTargetEnum target) =>
      own[target] ?? everything;

  /// With null for the target, for everything: each one's own is dropped.
  // REFACTOR: null means every target; a second method, choosingForAll,
  // would say it.
  AudioOutputsEntity choosing(
    AudioOutputTargetEnum? target,
    AudioOutputEntity? output,
  ) => target == null
      ? AudioOutputsEntity(everything: output)
      : AudioOutputsEntity(
          everything: everything,
          own: {
            for (final MapEntry(:key, :value) in own.entries)
              if (key != target) key: value,
            target: ?output,
          },
        );

  @override
  bool operator ==(Object other) =>
      other is AudioOutputsEntity &&
      other.everything == everything &&
      AudioOutputTargetEnum.values.every((t) => other.own[t] == own[t]);

  @override
  int get hashCode => Object.hash(
    everything,
    Object.hashAllUnordered(
      own.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
