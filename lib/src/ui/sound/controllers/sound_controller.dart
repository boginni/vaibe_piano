import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound_control_enum.dart';
import '../../../domain/dto/entities/sound_entity.dart';
import '../../../domain/dto/entities/sound_preset_entity.dart';
import '../../../domain/dto/entities/synth_channel_entity.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import '../../sound_presets/controllers/sound_presets_controller.dart';
import 'sound_store.dart';

// What is heard, channel by channel (the player, each of the song's
// instruments): each with its sound (a SoundFont preset or the synth piano),
// its controls and presets.
// It doesn't know where the notes come from, what shows them nor who else
// listens to them: it is told "play this note on this channel".
class SoundController {
  const SoundController(
    this.soundRepository,
    this.synthRepository, {
    required this.store,
    required this.soundPresetsController,
  });

  final SoundRepository soundRepository;
  final SynthRepository synthRepository;
  final SoundStore store;
  final SoundPresetsController soundPresetsController;

  Future<void> init() async {
    if (store.state is! SoundStoreInitialState) {
      return;
    }
    store.state = SoundStoreState.loading();

    final started = await soundRepository.start();
    if (started.isFailure) {
      store.state = SoundStoreState.failure(started.failure);
      started.failure.throwError();
    }

    final listed = await soundRepository.listSounds();
    final sounds = listed.isSuccess
        ? listed.success
        : const [SoundEntity.synthPiano];
    final sound = sounds.first;

    final selected = await soundRepository.selectSound(
      SynthChannelEntity.input,
      sound,
    );
    if (selected.isFailure) {
      store.state = SoundStoreState.failure(selected.failure);
      selected.failure.throwError();
    }

    store.state = SoundStoreState.ready(
      sounds: sounds,
      sound: sound,
      failure: listed.isFailure ? listed.failure : null,
    );
    await soundPresetsController.init();

    if (listed.isFailure) {
      listed.failure.throwError();
    }
  }

  // On the hot path. Nothing sounds until a sound is ready.
  void perform(SynthChannelEntity channel, MidiEvent event) {
    final state = store.state;
    if (state is! SoundStoreReadyState) {
      return;
    }
    if (event is NoteOn && state.channels[channel]?.muted == true) {
      return;
    }
    synthRepository.perform(channel, event);
    store.state = state.after(channel, event);
  }

  static const _previewChord = [60, 64, 67, 72];

  // A C major chord while held, to hear a channel's sound as its controls
  // change; muted or not.
  void preview(SynthChannelEntity channel, {required bool down}) {
    if (store.state is! SoundStoreReadyState) {
      return;
    }
    for (final note in _previewChord) {
      synthRepository.perform(
        channel,
        down ? NoteOn(note, 0.8) : NoteOff(note),
      );
    }
  }

  // A muted channel lets go of what it sounds and plays nothing more.
  void setMuted(SynthChannelEntity channel, {required bool muted}) {
    final state = store.state;
    if (state is! SoundStoreReadyState ||
        !state.channels.containsKey(channel)) {
      return;
    }
    if (muted) {
      synthRepository.release(channel);
    }
    store.state = state.withChannel(
      channel,
      state.channel(channel).copyWith(muted: muted),
    );
  }

  // A channel per instrument of the song open (none without one), each on
  // the sound closest to it, else on the player's. An instrument already
  // there keeps its sound and controls.
  Future<void> useInstruments(List<ScoreInstrumentEntity> instruments) async {
    final state = store.state;
    if (state is! SoundStoreReadyState) {
      return;
    }
    final wanted = {
      for (final instrument in instruments)
        SynthChannelEntity.part(instrument.part): instrument,
    };
    final gone = {
      for (final MapEntry(:key, :value) in state.instruments)
        if (wanted[key] != value.instrument) key,
    };
    for (final channel in gone) {
      synthRepository.release(channel);
      soundRepository.dropChannel(channel);
    }
    final fallback = state.channel(SynthChannelEntity.input).sound;
    final added = {
      for (final MapEntry(:key, :value) in wanted.entries)
        if (gone.contains(key) || !state.channels.containsKey(key))
          key: SoundChannelState.initial(
            soundRepository.soundFor(value) ?? fallback,
            instrument: value,
          ),
    };
    final kept = state.withoutChannels(gone);
    store.state = kept.copyWith(channels: {...kept.channels, ...added});
    await Future.wait([
      for (final MapEntry(:key, :value) in added.entries)
        _loadSound(key, value.sound),
    ]);
  }

  // Every control of the channel at once, as the preset has it.
  void applyPreset(SynthChannelEntity channel, SoundPresetEntity preset) {
    for (final MapEntry(:key, :value) in preset.controls.entries) {
      setControl(channel, key, value);
    }
  }

  // The channel's controls as they are now, to save as a preset.
  Map<SoundControlEnum, double> controls(SynthChannelEntity channel) =>
      switch (store.state) {
        final SoundStoreReadyState state => state.channel(channel).controls,
        _ => {
          for (final control in SoundControlEnum.values)
            control: control.initial,
        },
      };

  void setControl(
    SynthChannelEntity channel,
    SoundControlEnum control,
    double value,
  ) {
    perform(channel, ControlChange(control, value));
    if (channel == store.matched) {
      perform(SynthChannelEntity.input, ControlChange(control, value));
    }
  }

  // The player's channel takes the sound and controls of `channel` (the
  // instrument they play) and follows its changes; null lets it go.
  Future<void> matchInput(SynthChannelEntity? channel) async {
    store.matched = channel;
    final state = store.state;
    if (channel == null ||
        state is! SoundStoreReadyState ||
        !state.channels.containsKey(channel)) {
      return;
    }
    final source = state.channel(channel);
    for (final MapEntry(:key, :value) in source.controls.entries) {
      perform(SynthChannelEntity.input, ControlChange(key, value));
    }
    if (source.current != state.channel(SynthChannelEntity.input).current) {
      await _loadSound(SynthChannelEntity.input, source.current);
    }
  }

  void setPitchBend(SynthChannelEntity channel, double amount) =>
      perform(channel, PitchBend(amount));

  void releaseAll() {
    synthRepository.releaseAll();
    final state = store.state;
    if (state is SoundStoreReadyState) {
      store.state = state.released();
    }
  }

  Future<void> selectSound(
    SynthChannelEntity channel,
    SoundEntity choice,
  ) async {
    final state = store.state;
    if (state is! SoundStoreReadyState ||
        choice == state.channel(channel).current) {
      return;
    }
    await Future.wait([
      _loadSound(channel, choice),
      if (channel == store.matched)
        _loadSound(SynthChannelEntity.input, choice),
    ]);
  }

  // Loads it even when it is the one playing: a new SoundFont reuses ids.
  Future<void> _loadSound(
    SynthChannelEntity channel,
    SoundEntity choice,
  ) async {
    synthRepository.release(channel);
    final state = store.state;
    if (state is! SoundStoreReadyState ||
        !state.channels.containsKey(channel)) {
      return;
    }
    store.state = state
        .withChannel(
          channel,
          state.channel(channel).copyWith(loadingSound: choice).released(),
        )
        .copyWith(failure: null);

    final result = await soundRepository.selectSound(channel, choice);

    final current = store.state;
    if (current is! SoundStoreReadyState ||
        current.channels[channel]?.loadingSound != choice) {
      return;
    }
    final settled = current.channel(channel).copyWith(loadingSound: null);
    if (result.isFailure) {
      store.state = current
          .withChannel(channel, settled)
          .copyWith(failure: result.failure);
      result.failure.throwError();
    }
    store.state = current.withChannel(
      channel,
      settled.copyWith(sound: choice),
    );
  }

  // A SoundFont that reads replaces the sounds: the player gets its first
  // one, each instrument the one closest to it.
  Future<void> chooseSoundFont({required String label}) async {
    if (store.state is! SoundStoreReadyState) {
      return;
    }
    final chosen = await soundRepository.chooseSoundFont(label: label);
    final listed = chosen.isSuccess && chosen.success
        ? await soundRepository.listSounds()
        : null;
    final state = store.state;
    if (state is! SoundStoreReadyState) {
      return;
    }
    if (chosen.isFailure) {
      store.state = state.copyWith(failure: chosen.failure);
      chosen.failure.throwError();
    }
    if (listed == null) {
      return;
    }
    if (listed.isFailure) {
      store.state = state.copyWith(failure: listed.failure);
      listed.failure.throwError();
    }
    final first = listed.success.first;
    store.state = state.copyWith(sounds: listed.success, failure: null);
    await Future.wait([
      for (final MapEntry(:key, :value) in state.channels.entries)
        _loadSound(
          key,
          switch (value.instrument) {
            final instrument? => soundRepository.soundFor(instrument) ?? first,
            null => first,
          },
        ),
    ]);
  }
}
