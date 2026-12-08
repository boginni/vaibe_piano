import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/audio_output_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../devices/components/audio_output_menu_component.dart';

class ShellSettingsComponent extends StatelessWidget {
  const ShellSettingsComponent({
    super.key,
    required this.outputs,
    required this.selected,
    required this.onOpenOutputs,
    required this.onSelectOutput,
    this.failure,
  });

  final List<AudioOutputEntity> outputs;
  final AudioOutputEntity? selected;
  final Failure? failure;
  final VoidCallback? onOpenOutputs;
  final ValueChanged<AudioOutputEntity?>? onSelectOutput;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.settings),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(l10n.output_device, style: context.textTheme.labelLarge),
            AudioOutputMenuComponent(
              outputs: outputs,
              selected: selected,
              failure: failure,
              onOpen: onOpenOutputs,
              onSelect: onSelectOutput,
            ),
            Text(
              l10n.the_output_chosen_is_kept_for_the_next_time,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
