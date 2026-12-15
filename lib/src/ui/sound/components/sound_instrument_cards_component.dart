import 'dart:typed_data';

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
import '../../../domain/dto/entities/sound/sound_control_enum.dart';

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
    required this.hiddenParts,
    required this.onShowPart,
  });

  final List<ScoreInstrumentEntity> instruments;
  final SoundStore soundStore;
  final PlayAlongStore songStore;
  final void Function(SynthChannelEntity channel, bool muted) onMuted;
  final void Function(SynthChannelEntity channel, double volume) onVolume;
  final Widget Function(SynthChannelEntity channel) soundMenu;
  final Widget Function(SynthChannelEntity channel, String title) soundControls;

  /// The instruments the player chose not to see in the song view.
  final Set<String> hiddenParts;
  final void Function(String part, bool shown) onShowPart;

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
      hideOnSheet: l10n.hide_on_the_sheet,
      showOnSheet: l10n.show_on_the_sheet,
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

        final channels = {
          for (final instrument in instruments)
            SynthChannelEntity.part(instrument.part):
                ?state.channels[SynthChannelEntity.part(instrument.part)],
        };

        final names = {
          for (var i = 0; i < instruments.length; i++)
            SynthChannelEntity.part(instruments[i].part)
                .id: instruments[i].name.isEmpty
                ? l10n.instrument_x(i + 1)
                : instruments[i].name,
        };

        final byId = {for (final channel in channels.keys) channel.id: channel};

        return SynthMixerComponent(
          tracks: [
            for (final MapEntry(key: channel, value: channelState)
                in channels.entries)
              MixTrackEntity(
                id: channel.id,
                name: names[channel.id]!,
                notes: Float64List(0),
                source: channelState.muted
                    ? TrackSourceEnum.off
                    : TrackSourceEnum.synth,
                volume: channelState.controls[SoundControlEnum.volume]!,
                loading: channelState.loadingSound != null,
              ),
          ],
          instruments: const [],
          texts: texts,
          names: names,
          colors: {
            for (var i = 0; i < instruments.length; i++)
              SynthChannelEntity.part(instruments[i].part).id: colors.of(i),
          },
          notes: {
            for (final instrument in instruments)
              SynthChannelEntity.part(instrument.part).id: song.song.noteCount(
                instrument.part,
              ),
          },
          shown: {
            for (final instrument in instruments)
              SynthChannelEntity.part(instrument.part).id: !hiddenParts
                  .contains(instrument.part),
          },
          onShow: (id, shown) => onShowPart(byId[id]!.part!, shown),
          instrumentPickers: {
            for (final channel in channels.keys) channel.id: soundMenu(channel),
          },
          actions: {
            for (final channel in channels.keys)
              channel.id: soundControls(channel, names[channel.id]!),
          },
          onSource: (id, source) =>
              onMuted(byId[id]!, source == TrackSourceEnum.off),
          onVolume: (id, volume) => onVolume(byId[id]!, volume),
          onInstrument: (_, _) {},
        );
      },
    );
  }
}
