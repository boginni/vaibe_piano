import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../play_along/components/play_along_hands_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../../sound/controllers/sound_store.dart';
import 'practice_instrument_list_component.dart';
import '../../shell/components/shell_panel_section_component.dart';
import 'records/practice_instrument_record.dart';

class PracticeYourPartsComponent extends StatelessWidget {
  const PracticeYourPartsComponent({
    super.key,
    required this.songStore,
    required this.sheetStore,
    required this.soundStore,
    required this.onTogglePart,
    required this.onHands,
  });

  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;
  final SoundStore soundStore;
  final ValueChanged<String> onTogglePart;
  final ValueChanged<PlayAlongHandsEnum> onHands;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final colors = context.instrumentColors;

    return ListenableBuilder(
      listenable: Listenable.merge([songStore, sheetStore, soundStore]),
      builder: (context, child) {
        final state = songStore.state;

        if (state is! PlayAlongStoreSuccessState) {
          return const SizedBox.shrink();
        }

        final song = state.song;

        final view = sheetStore.state;

        final sounds = switch (soundStore.state) {
          SoundStoreSuccessState(:final channels) => channels,
          _ => const <SynthChannelEntity, SoundChannelState>{},
        };

        final instruments = song.pitchedInstruments;

        bool isYourTwoHandedPart(String part) =>
            state.parts.contains(part) && song.isTwoHanded(part);

        final twoHanded = [
          for (final i in instruments)
            if (isYourTwoHandedPart(i.part)) i.part,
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
                    l10n.tick_the_instruments_you_play,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  PracticeInstrumentListComponent(
                    instruments: [
                      for (var i = 0; i < instruments.length; i++)
                        PracticeInstrumentRecord(
                          name: instruments[i].name.isEmpty
                              ? l10n.instrument_x(i + 1)
                              : instruments[i].name,
                          sound:
                              sounds[SynthChannelEntity.part(
                                    instruments[i].part,
                                  )]
                                  ?.current
                                  .label(context),
                          color: colors.of(i),
                          isYours: state.parts.contains(instruments[i].part),
                          below: twoHanded.firstOrNull == instruments[i].part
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
          ],
        );
      },
    );
  }
}
