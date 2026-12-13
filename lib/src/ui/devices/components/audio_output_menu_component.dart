import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/widgets/menu_check_icon_widget.dart';

class AudioOutputMenuComponent extends StatelessWidget {
  const AudioOutputMenuComponent({
    super.key,
    required this.outputs,
    required this.selected,
    required this.unset,
    required this.onOpen,
    required this.onSelect,
  });

  final List<AudioOutputEntity> outputs;

  final AudioOutputEntity? selected;

  /// What it is called when none is selected.
  final String unset;

  final VoidCallback? onOpen;
  final ValueChanged<AudioOutputEntity?>? onSelect;

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;

    return MenuAnchor(
      onOpen: onOpen,
      menuChildren: [
        for (final output in [null, ...outputs])
          MenuItemButton(
            leadingIcon: MenuCheckIconWidget(visible: output == selected),
            onPressed: onSelect == null ? null : () => onSelect(output),
            child: Text(output?.name ?? unset),
          ),
      ],
      builder: (context, menu, _) {
        return Tooltip(
          message: context.l10n.audio_output,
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
                    Icons.speaker,
                    size: 18,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 190),
                    child: Text(
                      selected?.name ?? unset,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
