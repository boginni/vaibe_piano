import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/sound_character_entity.dart';
import '../../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';

class SoundStore extends ChangeNotifier
    implements ValueListenable<SoundStoreState> {
  SoundStoreState _state = SoundStoreState.initial();
  bool _matching = false;
  SynthChannelEntity? _matched;

  SoundChoiceEntity? soundToRestore;

  bool _openingSoundFont = false;

  SoundStoreState get state => _state;

  SoundStoreSuccessState? get successState => switch (_state) {
    final SoundStoreSuccessState successState => successState,
    _ => null,
  };

  SoundCharacterEntity characterOf(SynthChannelEntity channel) {
    final channelState = successState?.channels[channel];

    return channelState == null
        ? const SoundCharacterEntity()
        : SoundCharacterEntity(
            controls: channelState.controls,
            family: channelState.sound.family,
          );
  }

  set state(SoundStoreState newState) {
    if (identical(newState, _state)) {
      return;
    }

    _state = newState;
    notifyListeners();
  }

  bool get openingSoundFont => _openingSoundFont;

  set openingSoundFont(bool isOpeningSoundFont) {
    _openingSoundFont = isOpeningSoundFont;
    notifyListeners();
  }

  bool get matching => _matching;

  set matching(bool isMatching) {
    _matching = isMatching;
    notifyListeners();
  }

  SynthChannelEntity? get matched => _matched;

  set matched(SynthChannelEntity? newMatched) {
    _matched = newMatched;
    notifyListeners();
  }

  void updateChannel(
    SynthChannelEntity channel,
    SoundChannelState Function(SoundChannelState current) update,
  ) {
    final successState = this.successState;
    final channelState = successState?.channels[channel];

    if (successState != null && channelState != null) {
      state = successState.withChannel(channel, update(channelState));
    }
  }

  void clearFailure() {
    final successState = this.successState;

    if (successState != null) {
      state = successState.copyWith(failure: null);
    }
  }

  @override
  SoundStoreState get value => _state;
}

sealed class SoundStoreState {
  const SoundStoreState();

  factory SoundStoreState.initial() = SoundStoreInitialState;

  factory SoundStoreState.loading() = SoundStoreLoadingState;

  factory SoundStoreState.failure(Failure failure) = SoundStoreFailureState;

  factory SoundStoreState.success({
    required List<SoundEntity> sounds,
    required SoundEntity playerSound,
    required SynthChannelEntity playerChannel,
  }) => SoundStoreSuccessState(
    sounds: sounds,
    playerChannel: playerChannel,
    channels: {playerChannel: SoundChannelState.initial(playerSound)},
    failure: null,
  );
}

class SoundStoreInitialState extends SoundStoreState {
  const SoundStoreInitialState();
}

class SoundStoreLoadingState extends SoundStoreState {
  const SoundStoreLoadingState();
}

class SoundStoreFailureState extends SoundStoreState {
  const SoundStoreFailureState(this.failure);

  final Failure failure;
}

class SoundStoreSuccessState extends SoundStoreState {
  const SoundStoreSuccessState({
    required this.sounds,
    this.soundFonts = const [],
    this.openSoundFont,
    required this.playerChannel,
    required this.channels,
    required this.failure,
  });

  static const _unchanged = Object();

  final List<SoundEntity> sounds;

  final List<SoundFontEntity> soundFonts;
  final SoundFontEntity? openSoundFont;

  final SynthChannelEntity playerChannel;
  final Map<SynthChannelEntity, SoundChannelState> channels;

  SoundChannelState get player => channel(playerChannel);

  final Failure? failure;

  SoundChannelState channel(SynthChannelEntity channel) => channels[channel]!;

  Iterable<MapEntry<SynthChannelEntity, SoundChannelState>> get instruments =>
      channels.entries.where((e) => e.value.instrument != null);

  SoundStoreSuccessState after(SynthChannelEntity channel, MidiEvent event) {
    final previousChannel = channels[channel];

    if (previousChannel == null) {
      return this;
    }

    final updatedChannel = previousChannel.after(event);

    return identical(updatedChannel, previousChannel)
        ? this
        : withChannel(channel, updatedChannel);
  }

  SoundStoreSuccessState released() => copyWith(
    channels: {
      for (final channelSound in channels.entries)
        channelSound.key: channelSound.value.released(),
    },
  );

  SoundStoreSuccessState withChannel(
    SynthChannelEntity channel,
    SoundChannelState state,
  ) => copyWith(channels: {...channels, channel: state});

  SoundStoreSuccessState withoutChannels(Set<SynthChannelEntity> gone) =>
      copyWith(
        channels: {...channels}
          ..removeWhere((channel, _) => gone.contains(channel)),
      );

  SoundStoreSuccessState copyWith({
    List<SoundEntity>? sounds,
    List<SoundFontEntity>? soundFonts,
    Object? openSoundFont = _unchanged,
    Map<SynthChannelEntity, SoundChannelState>? channels,
    Object? failure = _unchanged,
  }) {
    return SoundStoreSuccessState(
      sounds: sounds ?? this.sounds,
      soundFonts: soundFonts ?? this.soundFonts,
      openSoundFont: identical(openSoundFont, _unchanged)
          ? this.openSoundFont
          : openSoundFont as SoundFontEntity?,
      playerChannel: playerChannel,
      channels: channels ?? this.channels,
      failure: identical(failure, _unchanged)
          ? this.failure
          : failure as Failure?,
    );
  }
}

final class SoundChannelState {
  const SoundChannelState({
    required this.sound,
    required this.loadingSound,
    required this.controls,
    required this.pitchBend,
    this.instrument,
    this.muted = false,
    this.preset,
  });

  factory SoundChannelState.initial(
    SoundEntity sound, {
    ScoreInstrumentEntity? instrument,
  }) => SoundChannelState(
    sound: sound,
    loadingSound: null,
    controls: {
      for (final control in SoundControlEnum.values) control: control.initial,
    },
    pitchBend: 0,
    instrument: instrument,
  );

  static const _unchanged = Object();

  final ScoreInstrumentEntity? instrument;

  final SoundEntity sound;
  final SoundEntity? loadingSound;
  final Map<SoundControlEnum, double> controls;
  final double pitchBend;

  final bool muted;

  final String? preset;

  SoundEntity get current => loadingSound ?? sound;

  SoundChannelState after(MidiEvent event) => switch (event) {
    NoteOnEvent() ||
    NoteOffEvent() ||
    SustainPedalEvent() ||
    ControllerChangeEvent() ||
    ProgramChangeEvent() => this,
    ControlChangeEvent(:final control, value: final controlValue) => copyWith(
      controls: {...controls, control: controlValue},
    ),
    PitchBendEvent(:final amount) => copyWith(pitchBend: amount),
  };

  SoundChannelState released() =>
      pitchBend == 0 ? this : copyWith(pitchBend: 0);

  SoundChannelState copyWith({
    SoundEntity? sound,
    Object? loadingSound = _unchanged,
    Map<SoundControlEnum, double>? controls,
    double? pitchBend,
    bool? muted,
    Object? preset = _unchanged,
  }) {
    return SoundChannelState(
      sound: sound ?? this.sound,
      loadingSound: identical(loadingSound, _unchanged)
          ? this.loadingSound
          : loadingSound as SoundEntity?,
      controls: controls ?? this.controls,
      pitchBend: pitchBend ?? this.pitchBend,
      instrument: instrument,
      muted: muted ?? this.muted,
      preset: identical(preset, _unchanged) ? this.preset : preset as String?,
    );
  }
}
