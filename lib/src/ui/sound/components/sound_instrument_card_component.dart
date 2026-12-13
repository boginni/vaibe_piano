import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:music_synth/music_synth.dart';

import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../controllers/sound_store.dart';

class SoundInstrumentCardComponent extends StatelessWidget {
  const SoundInstrumentCardComponent({
    super.key,
    required this.texts,
    required this.name,
    required this.color,
    required this.notes,
    required this.channel,
    required this.channelState,
    required this.onMuted,
    required this.onVolume,
    required this.soundMenu,
    required this.soundControls,
  });

  final SynthMixerTextsEntity texts;
  final String name;
  final Color color;
  final int notes;
  final SynthChannelEntity channel;
  final SoundChannelState channelState;
  final void Function(SynthChannelEntity channel, bool muted) onMuted;
  final void Function(SynthChannelEntity channel, double volume) onVolume;
  final Widget Function(SynthChannelEntity channel) soundMenu;
  final Widget Function(SynthChannelEntity channel, String title) soundControls;

  @override
  Widget build(BuildContext context) {
    return SynthTrackCardWidget(
      track: MixTrackEntity(
        id: channel.id,
        name: name,
        notes: Float64List(0),
        source: channelState.muted
            ? TrackSourceEnum.off
            : TrackSourceEnum.synth,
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
}
