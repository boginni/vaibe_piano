import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../../domain/dto/entities/devices/audio_outputs_entity.dart';
import '../../devices/components/audio_output_menu_component.dart';

class SettingsOutputMenuComponent extends StatelessWidget {
  const SettingsOutputMenuComponent({
    super.key,
    required this.target,
    required this.outputs,
    required this.chosen,
    required this.onOpen,
    required this.onSelect,
  });

  final AudioOutputTargetEnum? target;
  final List<AudioOutputEntity> outputs;
  final AudioOutputsEntity chosen;
  final VoidCallback? onOpen;
  final void Function(AudioOutputTargetEnum? target, AudioOutputEntity? output)?
  onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onSelect = this.onSelect;

    return AudioOutputMenuComponent(
      outputs: outputs,
      selected: target == null ? chosen.everything : chosen.own[target],
      unset: target == null ? l10n.system_default : l10n.same_as_everything,
      onOpen: onOpen,
      onSelect: onSelect == null ? null : (output) => onSelect(target, output),
    );
  }
}
