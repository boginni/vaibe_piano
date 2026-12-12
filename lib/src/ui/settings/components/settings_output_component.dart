import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../../domain/dto/entities/devices/audio_outputs_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../../devices/components/audio_output_menu_component.dart';
import 'settings_row_component.dart';

class SettingsOutputComponent extends StatelessWidget {
  const SettingsOutputComponent({
    super.key,
    required this.outputs,
    required this.chosen,
    required this.onOpen,
    required this.onSelect,
    this.failure,
  });

  final List<AudioOutputEntity> outputs;
  final AudioOutputsEntity chosen;
  final Failure? failure;
  final VoidCallback? onOpen;

  // With null for the target, for everything.
  final void Function(AudioOutputTargetEnum? target, AudioOutputEntity? output)?
  onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onSelect = this.onSelect;
    final failure = this.failure;

    Widget menu(AudioOutputTargetEnum? target) => AudioOutputMenuComponent(
      outputs: outputs,
      selected: target == null ? chosen.everything : chosen.own[target],
      unset: target == null ? l10n.system_default : l10n.same_as_everything,
      onOpen: onOpen,
      onSelect: onSelect == null ? null : (output) => onSelect(target, output),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          l10n.where_each_thing_is_heard,
          style: context.textTheme.labelLarge,
        ),
        SettingsRowComponent(
          title: l10n.everything,
          explanation: l10n.choosing_one_for_everything_sets_the_three_below,
          child: menu(null),
        ),
        const Divider(height: 1),
        SettingsRowComponent(
          title: l10n.my_sound,
          explanation: l10n.what_you_play,
          child: menu(AudioOutputTargetEnum.mySound),
        ),
        SettingsRowComponent(
          title: l10n.playback,
          explanation: l10n.the_song_played_by_the_app_and_the_accompaniment,
          child: menu(AudioOutputTargetEnum.playback),
        ),
        SettingsRowComponent(
          title: l10n.metronome,
          explanation: l10n.the_clicks_and_the_count_in,
          child: menu(AudioOutputTargetEnum.metronome),
        ),
        if (failure != null)
          Text(
            failure.message(context),
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.error,
            ),
          ),
        Text(
          l10n.a_second_device_is_heard_slightly_later_so_my_sound_stays_the_quickest,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
