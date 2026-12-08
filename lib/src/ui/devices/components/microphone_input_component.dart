import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/microphone_entity.dart';
import '../../app/extensions/failure_extensions.dart';

// The microphone as an input, on or off, and which one: it plays the notes
// it hears as keys would, without the synth (you hear your own instrument).
class MicrophoneInputComponent extends StatelessWidget {
  const MicrophoneInputComponent({
    super.key,
    required this.listening,
    required this.starting,
    required this.failure,
    required this.onListening,
    required this.microphones,
    required this.selected,
    required this.onOpen,
    required this.onSelect,
  });

  final bool listening;
  final bool starting;
  final Failure? failure;
  final ValueChanged<bool> onListening;
  final List<MicrophoneEntity> microphones;
  final MicrophoneEntity? selected;
  // Microphones come and go: they are listed again as the menu opens.
  final VoidCallback onOpen;
  final ValueChanged<MicrophoneEntity?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    MenuItemButton item(MicrophoneEntity? microphone) => MenuItemButton(
      leadingIcon: Icon(
        Icons.check,
        size: 18,
        color: microphone == selected ? null : Colors.transparent,
      ),
      onPressed: () => onSelect(microphone),
      child: Text(microphone?.name ?? l10n.system_default),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(listening ? Icons.mic : Icons.mic_none),
          title: Text(l10n.microphone),
          subtitle: Text(
            failure != null
                ? failure.message(context)
                : l10n.plays_the_notes_it_hears_one_at_a_time_without_the_synth,
            style: failure != null
                ? TextStyle(color: Theme.of(context).colorScheme.error)
                : null,
          ),
          value: listening,
          onChanged: starting ? null : onListening,
        ),
        MenuAnchor(
          onOpen: onOpen,
          menuChildren: [
            item(null),
            for (final microphone in microphones) item(microphone),
          ],
          builder: (context, menu, _) => Tooltip(
            message: l10n.microphone_device,
            child: TextButton.icon(
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.settings_voice_outlined, size: 18),
              label: Text(selected?.name ?? l10n.system_default),
            ),
          ),
        ),
      ],
    );
  }
}
