import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/shell/free_play_view_enum.dart';

// Without a song: whether the notes played rise from the instrument or are
// written on a blank sheet, as notes, dots or both.
class ShellFreePlayPickerComponent extends StatelessWidget {
  const ShellFreePlayPickerComponent({
    super.key,
    required this.view,
    required this.notes,
    required this.dots,
    required this.onView,
    required this.onNotes,
    required this.onDots,
  });

  final FreePlayViewEnum view;
  final bool notes;
  final bool dots;
  final ValueChanged<FreePlayViewEnum> onView;
  final ValueChanged<bool> onNotes;
  final ValueChanged<bool> onDots;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(
          l10n.notes_played_as,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<FreePlayViewEnum>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: FreePlayViewEnum.rising,
                  icon: const Icon(Icons.view_week_outlined),
                  label: Text(l10n.rising_notes),
                ),
                ButtonSegment(
                  value: FreePlayViewEnum.sheet,
                  icon: const Icon(Icons.description_outlined),
                  label: Text(l10n.blank_sheet),
                ),
                ButtonSegment(
                  value: FreePlayViewEnum.both,
                  icon: const Icon(Icons.vertical_split_outlined),
                  label: Text(l10n.both),
                ),
              ],
              selected: {view},
              onSelectionChanged: (s) => onView(s.first),
            ),
            if (view.showsSheet) ...[
              FilterChip(
                label: Text(l10n.write_notes),
                selected: notes,
                onSelected: onNotes,
              ),
              FilterChip(
                label: Text(l10n.draw_dots),
                selected: dots,
                onSelected: onDots,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
