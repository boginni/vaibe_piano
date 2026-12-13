import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:music_synth/music_synth.dart';

import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../controllers/sound_store.dart';
import 'sound_instrument_card_component.dart';

class SoundInstrumentCardsComponent extends StatelessWidget {
  const SoundInstrumentCardsComponent({
    super.key,
    required this.instruments,
    required this.soundStore,
    required this.songStore,
    required this.onMuted,
    required this.onVolume,
    required this.soundMenu,
    required this.soundControls,
  });

  final List<ScoreInstrumentEntity> instruments;
  final SoundStore soundStore;
  final PlayAlongStore songStore;
  final void Function(SynthChannelEntity channel, bool muted) onMuted;
  final void Function(SynthChannelEntity channel, double volume) onVolume;
  final Widget Function(SynthChannelEntity channel) soundMenu;
  final Widget Function(SynthChannelEntity channel, String title) soundControls;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final colors = context.instrumentColors;

    final texts = SynthMixerTextsEntity(
      instrumentSounds: l10n.instruments,
      soundFont: l10n.soundfonts,
      soundFontTooltip: '',
      simpleSynth: SoundEntity.synthPiano.label(context),
      simpleSynthTooltip: '',
      off: l10n.off,
      synth: l10n.on,
      synthTooltip: l10n.the_song_plays_this_instrument,
      original: '',
      originalTooltip: '',
      instrument: l10n.instrument,
      hideOnSheet: '',
      showOnSheet: '',
      xNotes: l10n.x_notes,
    );

    return ListenableBuilder(
      listenable: Listenable.merge([soundStore, songStore]),
      builder: (context, child) {
        final song = songStore.state;

        final state = soundStore.state;

        if (song is! PlayAlongStoreSuccessState ||
            state is! SoundStoreSuccessState) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (var i = 0; i < instruments.length; i++)
              if (state.channels[SynthChannelEntity.part(instruments[i].part)]
                  case final channelState?)
                SoundInstrumentCardComponent(
                  texts: texts,
                  name: instruments[i].name.isEmpty
                      ? l10n.instrument_x(i + 1)
                      : instruments[i].name,
                  color: colors.of(i),
                  notes: song.song.noteCount(instruments[i].part),
                  channel: SynthChannelEntity.part(instruments[i].part),
                  channelState: channelState,
                  onMuted: onMuted,
                  onVolume: onVolume,
                  soundMenu: soundMenu,
                  soundControls: soundControls,
                ),
          ],
        );
      },
    );
  }
}
