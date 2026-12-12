import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../controllers/microphone_input_store.dart';

// Which microphone pitch detection listens to.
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
        MenuItemButton item(MicrophoneEntity? microphone) => MenuItemButton(
          leadingIcon: Icon(
            Icons.check,
            size: 18,
            color: microphone == store.selected ? null : Colors.transparent,
          ),
          onPressed: () => onSelect(microphone),
          child: Text(microphone?.name ?? l10n.system_default),
        );
        return MenuAnchor(
          onOpen: onOpen,
          menuChildren: [
            item(null),
            for (final microphone in store.microphones) item(microphone),
          ],
          builder: (context, menu, _) => Tooltip(
            message: l10n.microphone_device,
            child: TextButton.icon(
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.settings_voice_outlined, size: 18),
              label: Text(store.selected?.name ?? l10n.system_default),
            ),
          ),
        );
      },
    );
  }
}
