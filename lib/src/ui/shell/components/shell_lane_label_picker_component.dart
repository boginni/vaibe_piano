import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/song_view/lane_label_enum.dart';

// What the notes in the lanes show: the finger or the note's name.
class ShellLaneLabelPickerComponent extends StatelessWidget {
  const ShellLaneLabelPickerComponent({
    super.key,
    required this.label,
    required this.onSelect,
  });

  final LaneLabelEnum label;
  final ValueChanged<LaneLabelEnum> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(
          l10n.falling_notes_show,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        SegmentedButton<LaneLabelEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: LaneLabelEnum.finger,
              icon: const Icon(Icons.back_hand_outlined),
              label: Text(l10n.finger),
            ),
            ButtonSegment(
              value: LaneLabelEnum.note,
              icon: const Icon(Icons.music_note_outlined),
              label: Text(l10n.note_name),
            ),
          ],
          selected: {label},
          onSelectionChanged: (s) => onSelect(s.first),
        ),
      ],
    );
  }
}
