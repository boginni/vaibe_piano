import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';

class SoundStore extends ChangeNotifier
    implements ValueListenable<SoundStoreState> {
  SoundStoreState _state = SoundStoreState.initial();
  bool _matching = false;
  SynthChannelEntity? _matched;

  // The player's sound from before, while the SoundFont it is in is left
  // unread: kept as it was, and taken up once that is loaded.
  SoundChoiceEntity? unread;

  bool _takingSoundFont = false;

  SoundStoreState get state => _state;

  set state(SoundStoreState value) {
    if (identical(value, _state)) {
      return;
    }
    _state = value;
    notifyListeners();
  }

  // Whether a SoundFont is being chosen, copied and read.
  bool get takingSoundFont => _takingSoundFont;

  set takingSoundFont(bool value) {
    _takingSoundFont = value;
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
    required SoundEntity sound,
    List<String> soundFonts = const [],
    String? soundFont,
    Map<SoundControlEnum, double>? controls,
    String? preset,
    Failure? failure,
  }) {
    return SoundStoreReadyState(
      sounds: sounds,
      soundFonts: soundFonts,
      soundFont: soundFont,
      channels: {
        SynthChannelEntity.input: SoundChannelState.initial(
          sound,
        ).copyWith(controls: controls, preset: preset),
      },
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
    this.soundFonts = const [],
    this.soundFont,
    required this.channels,
    required this.failure,
  });

  static const _unchanged = Object();

  final List<SoundEntity> sounds;

  // The files used lately, latest first.
  final List<String> soundFonts;

  // The one the sounds are from, null when only the synth piano is there.
  final String? soundFont;
  final Map<SynthChannelEntity, SoundChannelState> channels;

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
    List<String>? soundFonts,
    String? soundFont,
    Map<SynthChannelEntity, SoundChannelState>? channels,
    Object? failure = _unchanged,
  }) {
    return SoundStoreReadyState(
      sounds: sounds ?? this.sounds,
      soundFonts: soundFonts ?? this.soundFonts,
      soundFont: soundFont ?? this.soundFont,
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
