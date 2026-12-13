import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/shell/screen_layout_enum.dart';

class ShellLayoutPickerComponent extends StatelessWidget {
  const ShellLayoutPickerComponent({
    super.key,
    required this.layout,
    required this.onSelect,
    required this.hasSong,
  });

  final ScreenLayoutEnum layout;
  final ValueChanged<ScreenLayoutEnum> onSelect;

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
        SegmentedButton<ScreenLayoutEnum>(
          showSelectedIcon: false,
          segments: [
            for (final option in ScreenLayoutEnum.values)
              ButtonSegment(
                value: option,
                icon: Icon(switch (option) {
                  ScreenLayoutEnum.songAndInstrument =>
                    Icons.view_agenda_outlined,
                  ScreenLayoutEnum.song => Icons.article_outlined,
                  ScreenLayoutEnum.instrument => Icons.piano,
                }),
                label: Text(switch (option) {
                  ScreenLayoutEnum.songAndInstrument when hasSong =>
                    l10n.song_and_instrument,
                  ScreenLayoutEnum.songAndInstrument =>
                    l10n.notes_played_and_instrument,
                  ScreenLayoutEnum.song when hasSong => l10n.song_only,
                  ScreenLayoutEnum.song => l10n.notes_played_only,
                  ScreenLayoutEnum.instrument => l10n.instrument_only,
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
