import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../play_along/components/play_along_hands_component.dart';
import '../../play_along/components/play_along_practice_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../../sound/controllers/sound_store.dart';
import 'practice_instrument_list_component.dart';
import '../../shell/components/shell_panel_section_component.dart';

class PracticeYourPartsComponent extends StatelessWidget {
  const PracticeYourPartsComponent({
    super.key,
    required this.songStore,
    required this.sheetStore,
    required this.soundStore,
    required this.onTogglePart,
    required this.onHands,
    required this.onAccompaniment,
    required this.onRestartOnMistakes,
    required this.onMode,
  });

  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;
  final SoundStore soundStore;
  final ValueChanged<String> onTogglePart;
  final ValueChanged<PlayAlongHandsEnum> onHands;
  final ValueChanged<bool> onAccompaniment;
  final ValueChanged<bool> onRestartOnMistakes;
  final ValueChanged<PracticeModeEnum> onMode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.instrumentColors;
    return ListenableBuilder(
      listenable: Listenable.merge([songStore, sheetStore, soundStore]),
      builder: (context, child) {
        final state = songStore.state;
        if (state is! PlayAlongStoreReadyState) {
          return const SizedBox.shrink();
        }
        final song = state.song;
        final view = sheetStore.state;
        final sounds = switch (soundStore.state) {
          SoundStoreReadyState(:final channels) => channels,
          _ => const <SynthChannelEntity, SoundChannelState>{},
        };
        final instruments = song.instruments;
        final twoHanded = [
          for (final i in instruments)
            if (state.parts.contains(i.part) && song.isTwoHanded(i.part))
              i.part,
        ];
        final hands = PlayAlongHandsComponent(
          hands: view.hands,
          onHands: onHands,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (instruments.isNotEmpty) ...[
              const Divider(),
              ShellPanelSectionComponent(
                icon: Icons.queue_music,
                title: l10n.your_parts,
                children: [
                  Text(
                    l10n.tick_the_ones_you_play_the_song_waits_for_their_notes,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  PracticeInstrumentListComponent(
                    instruments: [
                      for (final (i, instrument) in instruments.indexed)
                        (
                          name: instrument.name.isEmpty
                              ? l10n.instrument_x(i + 1)
                              : instrument.name,
                          sound:
                              sounds[SynthChannelEntity.part(
                                    instrument.part,
                                  )]
                                  ?.current
                                  .label(context),
                          color: colors.of(i),
                          yours: state.parts.contains(instrument.part),
                          below: twoHanded.firstOrNull == instrument.part
                              ? twoHanded.length > 1
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        spacing: 6,
                                        children: [
                                          Text(
                                            l10n.hands_for_every_instrument_with_two_staves,
                                            style: context.textTheme.bodySmall,
                                          ),
                                          hands,
                                        ],
                                      )
                                    : hands
                              : null,
                        ),
                    ],
                    onToggle: (i) => onTogglePart(instruments[i].part),
                  ),
                ],
              ),
            ],
            const Divider(),
            ShellPanelSectionComponent(
              icon: Icons.school_outlined,
              title: l10n.options,
              children: [
                PlayAlongPracticeComponent(
                  song: song,
                  parts: state.parts,
                  view: view,
                  onAccompaniment: onAccompaniment,
                  onRestartOnMistakes: onRestartOnMistakes,
                  onMode: onMode,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
