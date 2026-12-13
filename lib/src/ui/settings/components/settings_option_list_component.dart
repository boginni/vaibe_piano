import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import 'settings_section_component.dart';

/// A choice of one, each option heard before it is picked.
class SettingsOptionListComponent<T extends Enum> extends StatelessWidget {
  const SettingsOptionListComponent({
    super.key,
    required this.title,
    required this.explanation,
    required this.options,
    required this.selected,
    required this.previewing,
    required this.onSelect,
    required this.onPreview,
  });

  final String title;
  final String explanation;
  final Map<T, String> options;
  final T selected;

  /// The one being heard, of this choice or of another.
  final Enum? previewing;
  final ValueChanged<T> onSelect;
  final ValueChanged<T> onPreview;

  @override
  Widget build(BuildContext context) {
    return SettingsSectionComponent(
      title: title,
      child: RadioGroup<T>(
        groupValue: selected,
        onChanged: (option) {
          if (option != null) {
            onSelect(option);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              explanation,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            for (final MapEntry(key: option, value: label) in options.entries)
              RadioListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: option,
                title: Text(label),
                secondary: IconButton(
                  tooltip: option == previewing
                      ? context.l10n.stop
                      : context.l10n.listen_to_x(label),
                  onPressed: () => onPreview(option),
                  icon: Icon(
                    option == previewing
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outline,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
