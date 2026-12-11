import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/song_view/song_view_enum.dart';

class ShellViewsComponent extends StatelessWidget {
  const ShellViewsComponent({
    super.key,
    required this.songView,
    required this.instrumentView,
    required this.onSongView,
    required this.onInstrumentView,
    required this.hasSong,
  });

  final SongViewEnum songView;
  final InstrumentViewEnum instrumentView;
  final ValueChanged<SongViewEnum> onSongView;
  final ValueChanged<InstrumentViewEnum> onInstrumentView;

  final bool hasSong;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = Theme.of(context).textTheme.labelMedium;
    Widget group(String title, Widget picker) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(title, style: label),
        picker,
      ],
    );
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      children: [
        if (hasSong) ...[
          Text(l10n.song_shown_as, style: label),
          SegmentedButton<SongViewEnum>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: SongViewEnum.sheet,
                icon: const Icon(Icons.description_outlined),
                label: Text(l10n.sheet),
              ),
              ButtonSegment(
                value: SongViewEnum.falling,
                icon: const Icon(Icons.view_week_outlined),
                label: Text(l10n.falling_notes),
                tooltip: l10n
                    .notes_fall_onto_the_instrument_without_a_song_they_rise,
              ),
              ButtonSegment(
                value: SongViewEnum.fallingAndSheet,
                label: Text(l10n.both),
              ),
            ],
            selected: {songView},
            onSelectionChanged: (s) => onSongView(s.first),
          ),
        ],
        group(
          l10n.virtual_instrument,
          SegmentedButton<InstrumentViewEnum>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: InstrumentViewEnum.piano,
                icon: const Icon(Icons.piano),
                label: Text(l10n.piano),
              ),
              ButtonSegment(
                value: InstrumentViewEnum.violin,
                icon: const Icon(Icons.straighten),
                label: Text(l10n.violin),
              ),
              ButtonSegment(
                value: InstrumentViewEnum.viola,
                icon: const Icon(Icons.straighten),
                label: Text(l10n.viola),
              ),
            ],
            selected: {instrumentView},
            onSelectionChanged: (s) => onInstrumentView(s.first),
          ),
        ),
      ],
    );
  }
}
