import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/practice_layout_enum.dart';

class PracticeLayoutPickerComponent extends StatelessWidget {
  const PracticeLayoutPickerComponent({
    super.key,
    required this.layout,
    required this.onSelect,
    required this.hasSong,
  });

  final PracticeLayoutEnum layout;
  final ValueChanged<PracticeLayoutEnum> onSelect;

  // Without a song its space shows the notes played, rising: the labels say
  // so.
  final bool hasSong;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(l10n.layout, style: Theme.of(context).textTheme.labelMedium),
        SegmentedButton<PracticeLayoutEnum>(
          showSelectedIcon: false,
          segments: [
            for (final option in PracticeLayoutEnum.values)
              ButtonSegment(
                value: option,
                icon: Icon(switch (option) {
                  PracticeLayoutEnum.songAndInstrument =>
                    Icons.view_agenda_outlined,
                  PracticeLayoutEnum.song => Icons.article_outlined,
                  PracticeLayoutEnum.instrument => Icons.piano,
                }),
                label: Text(switch (option) {
                  PracticeLayoutEnum.songAndInstrument when hasSong =>
                    l10n.song_and_instrument,
                  PracticeLayoutEnum.songAndInstrument =>
                    l10n.notes_played_and_instrument,
                  PracticeLayoutEnum.song when hasSong => l10n.song_only,
                  PracticeLayoutEnum.song => l10n.notes_played_only,
                  PracticeLayoutEnum.instrument => l10n.instrument_only,
                }),
              ),
          ],
          selected: {layout},
          onSelectionChanged: (s) => onSelect(s.first),
        ),
      ],
    );
  }
}
