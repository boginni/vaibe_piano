import 'dart:typed_data';

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:music_synth/music_synth.dart';

import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../controllers/sound_store.dart';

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
        if (song is! PlayAlongStoreReadyState ||
            state is! SoundStoreReadyState) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final (i, instrument) in instruments.indexed)
              if (state.channels[SynthChannelEntity.part(instrument.part)]
                  case final channelState?)
                _card(
                  texts: texts,
                  name: instrument.name.isEmpty
                      ? l10n.instrument_x(i + 1)
                      : instrument.name,
                  color: colors.of(i),
                  notes: song.song.noteCount(instrument.part),
                  channel: SynthChannelEntity.part(instrument.part),
                  channelState: channelState,
                ),
          ],
        );
      },
    );
  }

  Widget _card({
    required SynthMixerTextsEntity texts,
    required String name,
    required Color color,
    required int notes,
    required SynthChannelEntity channel,
    required SoundChannelState channelState,
  }) => SynthTrackCardWidget(
    track: MixTrackEntity(
      id: channel.id,
      name: name,
      notes: Float64List(0),
      source: channelState.muted ? TrackSourceEnum.off : TrackSourceEnum.synth,
      volume: channelState.controls[SoundControlEnum.volume]!,
      loading: channelState.loadingSound != null,
    ),
    name: name,
    color: color,
    notes: notes,
    instruments: const [],
    texts: texts,
    onSource: (source) => onMuted(channel, source == TrackSourceEnum.off),
    onVolume: (volume) => onVolume(channel, volume),
    onInstrument: (_) {},
    instrumentPicker: soundMenu(channel),
    action: soundControls(channel, name),
  );
}
