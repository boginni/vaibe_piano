import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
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

  // Waits here until the SoundFont it belongs to is open.
  SoundChoiceEntity? soundToRestore;

  bool _openingSoundFont = false;

  SoundStoreState get state => _state;

  SoundStoreReadyState? get readyState => switch (_state) {
    final SoundStoreReadyState readyState => readyState,
    _ => null,
  };

  set state(SoundStoreState value) {
    if (identical(value, _state)) {
      return;
    }
    _state = value;
    notifyListeners();
  }

  bool get openingSoundFont => _openingSoundFont;

  set openingSoundFont(bool value) {
    _openingSoundFont = value;
    notifyListeners();
  }

  bool get matching => _matching;

  set matching(bool value) {
    _matching = value;
    notifyListeners();
  }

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

  factory SoundStoreState.ready({
    required List<SoundEntity> sounds,
    required SoundEntity playerSound,
    required SynthChannelEntity playerChannel,
  }) => SoundStoreReadyState(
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

class SoundStoreReadyState extends SoundStoreState {
  const SoundStoreReadyState({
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

  SoundFontEntity? get lastUsedSoundFont => soundFonts.firstOrNull;

  final SynthChannelEntity playerChannel;
  final Map<SynthChannelEntity, SoundChannelState> channels;

  SoundChannelState get player => channel(playerChannel);

  final Failure? failure;

  SoundChannelState channel(SynthChannelEntity channel) => channels[channel]!;

  Iterable<MapEntry<SynthChannelEntity, SoundChannelState>> get instruments =>
      channels.entries.where((e) => e.value.instrument != null);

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
    List<SoundFontEntity>? soundFonts,
    SoundFontEntity? openSoundFont,
    Map<SynthChannelEntity, SoundChannelState>? channels,
    Object? failure = _unchanged,
  }) {
    return SoundStoreReadyState(
      sounds: sounds ?? this.sounds,
      soundFonts: soundFonts ?? this.soundFonts,
      openSoundFont: openSoundFont ?? this.openSoundFont,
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

  // The preset the controls started from, by its id.
  final String? preset;

  SoundEntity get current => loadingSound ?? sound;

  SoundChannelState after(MidiEvent event) => switch (event) {
    NoteOn() ||
    NoteOff() ||
    SustainPedal() ||
    ControllerChange() ||
    ProgramChange() => this,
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
