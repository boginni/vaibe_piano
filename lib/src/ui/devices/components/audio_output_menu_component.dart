import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/audio_output_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';

class AudioOutputMenuComponent extends StatelessWidget {
  const AudioOutputMenuComponent({
    super.key,
    required this.outputs,
    required this.selected,
    required this.onOpen,
    required this.onSelect,
    this.failure,
  });

  final List<AudioOutputEntity> outputs;

  // Null is the system default.
  final AudioOutputEntity? selected;
  final Failure? failure;

  // Null while the audio engine is not running.
  final VoidCallback? onOpen;
  final ValueChanged<AudioOutputEntity?>? onSelect;

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;
    final failure = this.failure;

    MenuItemButton item(AudioOutputEntity? output) => MenuItemButton(
      leadingIcon: Icon(
        Icons.check,
        size: 18,
        color: output == selected ? null : Colors.transparent,
      ),
      onPressed: onSelect == null ? null : () => onSelect(output),
      child: Text(output?.name ?? context.l10n.system_default),
    );

    return MenuAnchor(
      // Outputs come and go, so look again each time the menu opens.
      onOpen: onOpen,
      menuChildren: [
        item(null),
        for (final output in outputs) item(output),
      ],
      builder: (context, menu, _) => Tooltip(
        message: failure?.message(context) ?? context.l10n.audio_output,
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onSelect == null
              ? null
              : () => menu.isOpen ? menu.close() : menu.open(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(
                  failure == null ? Icons.speaker : Icons.error_outline,
                  size: 18,
                  color: failure == null
                      ? context.colorScheme.onSurfaceVariant
                      : context.colorScheme.error,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Text(
                    selected?.name ?? context.l10n.system_default,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
