import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../app/extensions/context_extensions.dart';

class SoundPresetsComponent extends StatelessWidget {
  const SoundPresetsComponent({
    super.key,
    required this.presets,
    required this.recent,
    required this.nameField,
    required this.enabled,
    required this.onApply,
    required this.onOverwrite,
    required this.onRestore,
    required this.onStartNaming,
    required this.onSave,
    required this.onDelete,
  });

  final List<SoundPresetEntity> presets;
  final List<SoundPresetEntity> recent;
  final TextEditingController nameField;
  final bool enabled;
  final ValueChanged<SoundPresetEntity> onApply;
  final ValueChanged<SoundPresetEntity> onOverwrite;
  final ValueChanged<BuiltInSoundPresetEnum> onRestore;
  final VoidCallback onStartNaming;
  final VoidCallback onSave;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final builtIn = [
      for (final preset in presets)
        if (preset.builtIn != null) preset,
    ];
    final saved = [
      for (final preset in presets)
        if (preset.name != null) preset,
    ];
    return MenuAnchor(
      menuChildren: [
        if (recent.isNotEmpty) ...[
          _header(context, l10n.recently_used),
          for (final preset in recent)
            MenuItemButton(
              leadingIcon: const Icon(Icons.history, size: 18),
              onPressed: () => onApply(preset),
              child: Text(label(context, preset)),
            ),
          const Divider(),
        ],
        _header(context, l10n.built_in),
        for (final preset in builtIn)
          MenuItemButton(
            onPressed: () => onApply(preset),
            trailingIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _overwriteButton(context, preset),
                IconButton(
                  tooltip: l10n.restore_the_original,
                  icon: const Icon(Icons.restore, size: 18),
                  onPressed: preset.edited
                      ? () => onRestore(preset.builtIn!)
                      : null,
                ),
              ],
            ),
            child: Text(label(context, preset)),
          ),
        if (saved.isNotEmpty) ...[
          const Divider(),
          _header(context, l10n.yours),
          for (final preset in saved)
            MenuItemButton(
              onPressed: () => onApply(preset),
              trailingIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _overwriteButton(context, preset),
                  IconButton(
                    tooltip: l10n.delete_this_preset,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => onDelete(preset.name!),
                  ),
                ],
              ),
              child: Text(preset.name!),
            ),
        ],
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.add),
          onPressed: () => _askName(context),
          child: Text(l10n.save_these_settings_as_a_new_preset),
        ),
      ],
      builder: (context, menu, child) => OutlinedButton.icon(
        onPressed: enabled
            ? () => menu.isOpen ? menu.close() : menu.open()
            : null,
        icon: const Icon(Icons.tune),
        label: Text(l10n.presets),
      ),
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
    child: Text(
      text,
      style: context.textTheme.labelSmall?.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
    ),
  );

  Widget _overwriteButton(BuildContext context, SoundPresetEntity preset) =>
      IconButton(
        tooltip: context.l10n.save_the_current_settings_into_this_preset,
        icon: const Icon(Icons.save_outlined, size: 18),
        onPressed: () => onOverwrite(preset),
      );

  Future<void> _askName(BuildContext context) async {
    final l10n = context.l10n;
    onStartNaming();
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.save_these_settings),
        content: TextField(
          controller: nameField,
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

  // As it is called, and whether a built-in one was saved over.
  static String label(BuildContext context, SoundPresetEntity preset) =>
      preset.edited
      ? context.l10n.x_edited(name(context, preset))
      : name(context, preset);

  static String name(BuildContext context, SoundPresetEntity preset) =>
      switch (preset.builtIn) {
        null => preset.name!,
        .piano => context.l10n.clean_piano,
        .concertHall => context.l10n.concert_hall,
        .harpsichord => context.l10n.harpsichord,
        .cathedralOrgan => context.l10n.cathedral_organ,
        .baroqueOrgan => context.l10n.baroque_organ,
        .theatreOrgan => context.l10n.theatre_organ,
        .softPad => context.l10n.soft_pad,
      };
}
