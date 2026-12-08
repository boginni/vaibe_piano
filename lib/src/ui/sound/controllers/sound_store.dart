import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound_control_enum.dart';
import '../../../domain/dto/entities/sound_entity.dart';
import '../../../domain/dto/entities/synth_channel_entity.dart';

class SoundStore extends ChangeNotifier
    implements ValueListenable<SoundStoreState> {
  SoundStoreState _state = SoundStoreState.initial();
  bool _matching = false;
  SynthChannelEntity? _matched;

  SoundStoreState get state => _state;

  set state(SoundStoreState value) {
    if (identical(value, _state)) {
      return;
    }
    _state = value;
    notifyListeners();
  }

  // Whether the player's sound matches the instrument they play.
  bool get matching => _matching;

  set matching(bool value) {
    _matching = value;
    notifyListeners();
  }

  // The instrument's channel the player's follows while matching.
  SynthChannelEntity? get matched => _matched;

  set matched(SynthChannelEntity? value) {
    _matched = value;
    notifyListeners();
  }

  @override
  SoundStoreState get value => _state;
}

sealed class SoundStoreState {
  const SoundStoreState();

  factory SoundStoreState.initial() = SoundStoreInitialState;

  factory SoundStoreState.loading() = SoundStoreLoadingState;

  factory SoundStoreState.failure(Failure failure) = SoundStoreFailureState;

  // The player's channel; the song's instruments get theirs once it opens.
  factory SoundStoreState.ready({
    required List<SoundEntity> sounds,
    required SoundEntity sound,
    Failure? failure,
  }) {
    return SoundStoreReadyState(
      sounds: sounds,
      channels: {SynthChannelEntity.input: SoundChannelState.initial(sound)},
      failure: failure,
    );
  }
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

class SoundStoreReadyState extends SoundStoreState {
  const SoundStoreReadyState({
    required this.sounds,
    required this.channels,
    required this.failure,
  });

  static const _unchanged = Object();

  final List<SoundEntity> sounds;
  final Map<SynthChannelEntity, SoundChannelState> channels;

  // A problem the sound keeps playing through.
  final Failure? failure;

  SoundChannelState channel(SynthChannelEntity channel) => channels[channel]!;

  // The song's instruments' channels, in the score's order.
  Iterable<MapEntry<SynthChannelEntity, SoundChannelState>> get instruments =>
      channels.entries.where((e) => e.value.instrument != null);

  // The same state when the event changes nothing kept, so nothing redraws.
  SoundStoreReadyState after(SynthChannelEntity channel, MidiEvent event) {
    final before = channels[channel];
    if (before == null) {
      return this;
    }
    final after = before.after(event);
    return identical(after, before) ? this : withChannel(channel, after);
  }

  SoundStoreReadyState released() => copyWith(
    channels: {
      for (final MapEntry(:key, :value) in channels.entries)
        key: value.released(),
    },
  );

  SoundStoreReadyState withChannel(
    SynthChannelEntity channel,
    SoundChannelState state,
  ) => copyWith(channels: {...channels, channel: state});

  SoundStoreReadyState withoutChannels(Set<SynthChannelEntity> gone) =>
      copyWith(
        channels: {
          for (final MapEntry(:key, :value) in channels.entries)
            if (!gone.contains(key)) key: value,
        },
      );

  SoundStoreReadyState copyWith({
    List<SoundEntity>? sounds,
    Map<SynthChannelEntity, SoundChannelState>? channels,
    Object? failure = _unchanged,
  }) {
    return SoundStoreReadyState(
      sounds: sounds ?? this.sounds,
      channels: channels ?? this.channels,
      failure: identical(failure, _unchanged)
          ? this.failure
          : failure as Failure?,
    );
  }
}

// One channel's sound and controls, and the song's instrument it plays.
final class SoundChannelState {
  const SoundChannelState({
    required this.sound,
    required this.loadingSound,
    required this.controls,
    required this.pitchBend,
    this.instrument,
    this.muted = false,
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

  // Left out of playback and accompaniment: its notes don't sound.
  final bool muted;

  // What shows in the menu: the sound being loaded, else the one playing.
  SoundEntity get current => loadingSound ?? sound;

  SoundChannelState after(MidiEvent event) => switch (event) {
    NoteOn() || NoteOff() || SustainPedal() => this,
    ControlChange(:final control, :final value) => copyWith(
      controls: {...controls, control: value},
    ),
    PitchBend(:final amount) => copyWith(pitchBend: amount),
  };

  SoundChannelState released() =>
      pitchBend == 0 ? this : copyWith(pitchBend: 0);

  SoundChannelState copyWith({
    SoundEntity? sound,
    Object? loadingSound = _unchanged,
    Map<SoundControlEnum, double>? controls,
    double? pitchBend,
    bool? muted,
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
    );
  }
}
