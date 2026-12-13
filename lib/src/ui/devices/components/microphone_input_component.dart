import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../../app/widgets/menu_check_icon_widget.dart';
import '../controllers/microphone_input_store.dart';

class MicrophoneInputComponent extends StatelessWidget {
  const MicrophoneInputComponent({
    super.key,
    required this.store,
    required this.onOpen,
    required this.onSelect,
  });

  final MicrophoneInputStore store;
  final VoidCallback onOpen;
  final ValueChanged<MicrophoneEntity?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return MenuAnchor(
          onOpen: onOpen,
          menuChildren: [
            for (final microphone in [null, ...store.microphones])
              MenuItemButton(
                leadingIcon: MenuCheckIconWidget(
                  visible: microphone == store.selected,
                ),
                onPressed: () => onSelect(microphone),
                child: Text(microphone?.name ?? l10n.system_default),
              ),
          ],
          builder: (context, menu, _) {
            return Tooltip(
              message: l10n.microphone_device,
              child: TextButton.icon(
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                icon: const Icon(Icons.settings_voice_outlined, size: 18),
                label: Text(store.selected?.name ?? l10n.system_default),
              ),
            );
          },
        );
      },
    );
  }
}
