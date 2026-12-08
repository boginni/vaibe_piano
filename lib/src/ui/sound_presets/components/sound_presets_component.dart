import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/built_in_sound_preset_enum.dart';
import '../../../domain/dto/entities/sound_preset_entity.dart';

// A menu of the presets: built in first, then the saved ones (each can be
// deleted), and saving the controls as they are now under a name.
class SoundPresetsComponent extends StatelessWidget {
  const SoundPresetsComponent({
    super.key,
    required this.presets,
    required this.name,
    required this.onApply,
    required this.onStartNaming,
    required this.onSave,
    required this.onDelete,
  });

  final List<SoundPresetEntity> presets;
  final TextEditingController name;
  final ValueChanged<SoundPresetEntity> onApply;
  final VoidCallback onStartNaming;
  final VoidCallback onSave;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final saved = [
      for (final preset in presets)
        if (preset.name != null) preset,
    ];
    return MenuAnchor(
      menuChildren: [
        for (final preset in presets)
          if (preset.builtIn case final builtIn?)
            MenuItemButton(
              onPressed: () => onApply(preset),
              child: Text(_builtInName(context, builtIn)),
            ),
        if (saved.isNotEmpty) const Divider(),
        for (final preset in saved)
          MenuItemButton(
            onPressed: () => onApply(preset),
            trailingIcon: IconButton(
              tooltip: l10n.delete_this_preset,
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => onDelete(preset.name!),
            ),
            child: Text(preset.name!),
          ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.save_outlined),
          onPressed: () => _askName(context),
          child: Text(l10n.save_these_settings),
        ),
      ],
      builder: (context, menu, child) => OutlinedButton.icon(
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.tune),
        label: Text(l10n.presets),
      ),
    );
  }

  Future<void> _askName(BuildContext context) async {
    final l10n = context.l10n;
    onStartNaming();
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.save_these_settings),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.name),
          onSubmitted: (_) => Navigator.of(context).pop(true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (save ?? false) {
      onSave();
    }
  }

  static String _builtInName(
    BuildContext context,
    BuiltInSoundPresetEnum preset,
  ) => switch (preset) {
    BuiltInSoundPresetEnum.piano => context.l10n.clean_piano,
    BuiltInSoundPresetEnum.concertHall => context.l10n.concert_hall,
    BuiltInSoundPresetEnum.cathedralOrgan => context.l10n.cathedral_organ,
    BuiltInSoundPresetEnum.softPad => context.l10n.soft_pad,
  };
}
