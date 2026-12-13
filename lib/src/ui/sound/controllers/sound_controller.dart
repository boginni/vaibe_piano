import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/repositories/sound_choice_repository.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import '../../sound_presets/controllers/sound_presets_controller.dart';
import 'sound_store.dart';

class SoundController {
  const SoundController(
    this.soundRepository,
    this.synthRepository,
    this.soundChoiceRepository, {
    required this.store,
    required this.soundPresetsController,
  });

  final SoundRepository soundRepository;
  final SynthRepository synthRepository;
  final SoundChoiceRepository soundChoiceRepository;
  final SoundStore store;
  final SoundPresetsController soundPresetsController;

  void setReverbAdded(bool added) => synthRepository.setReverbAdded(added);

  // Without the SoundFont it is ready at once, on the synth piano.
  Future<void> init({bool soundFont = true}) async {
    if (store.state is! SoundStoreInitialState) {
      return;
    }
    store.state = SoundStoreState.loading();

    final started = await soundRepository.start();
    if (started.isFailure) {
      store.state = SoundStoreState.failure(started.failure);
      started.failure.throwError();
    }

    final listed = await soundRepository.listSounds(soundFont: soundFont);
    final sounds = listed.isSuccess
        ? listed.success
        : const [SoundEntity.synthPiano];
    final saved = await soundChoiceRepository.read();
    final choice = saved.isSuccess ? saved.success : null;
    var sound = choice?.among(sounds) ?? sounds.first;

    var selected = await soundRepository.selectSound(
      SynthChannelEntity.input,
      sound,
    );
    if (selected.isFailure && sound != sounds.first) {
      sound = sounds.first;
      selected = await soundRepository.selectSound(
        SynthChannelEntity.input,
        sound,
      );
    }
    if (selected.isFailure) {
      store.state = SoundStoreState.failure(selected.failure);
      selected.failure.throwError();
    }

    final recent = await soundRepository.recentSoundFonts();
    final soundFonts = recent.isSuccess ? recent.success : const <String>[];
    if (!soundFont && choice != null && choice.among(sounds) == null) {
      store.unread = choice;
    }
    store.state = SoundStoreState.ready(
      sounds: sounds,
      sound: sound,
      soundFonts: soundFonts,
      soundFont: sounds.length > 1 ? soundFonts.firstOrNull : null,
      controls: choice?.controls,
      preset: choice?.preset,
      failure: listed.isFailure
          ? listed.failure
          : saved.isFailure
          ? saved.failure
          : null,
    );
    if (choice != null) {
      store.matching = choice.matching;
      for (final MapEntry(:key, :value) in choice.controls.entries) {
        synthRepository.perform(
          SynthChannelEntity.input,
          ControlChange(key, value),
        );
      }
    }
    await soundPresetsController.init();

    if (listed.isFailure) {
      listed.failure.throwError();
    }
    if (saved.isFailure) {
      saved.failure.throwError();
    }
  }

  // Keeps the player's sound for the next run.
  Future<void> _keep() async {
    final state = store.state;
    if (state is! SoundStoreReadyState) {
      return;
    }
    final channel = state.channel(SynthChannelEntity.input);
    final result = await soundChoiceRepository.save(
      SoundChoiceEntity(
        soundId: store.unread?.soundId ?? channel.sound.id,
        soundName: store.unread?.soundName ?? channel.sound.name,
        controls: channel.controls,
        preset: channel.preset,
        matching: store.matching,
      ),
    );
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> keepNow() async {
    final result = await soundChoiceRepository.flush();
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  void setMatching(bool on) {
    store.matching = on;
    unawaited(_keep());
  }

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
    if (event is ControlChange && channel == SynthChannelEntity.input) {
      unawaited(_keep());
    }
  }

  static const _previewChord = [60, 64, 67, 72];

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

  void applyPreset(SynthChannelEntity channel, SoundPresetEntity preset) {
    for (final MapEntry(:key, :value) in preset.controls.entries) {
      setControl(channel, key, value);
    }
    _setPreset(channel, preset.id);
  }

  void _setPreset(SynthChannelEntity channel, String? id) {
    final state = store.state;
    if (state is! SoundStoreReadyState) {
      return;
    }
    store.state = state.copyWith(
      channels: {
        for (final MapEntry(:key, :value) in state.channels.entries)
          key:
              key == channel ||
                  (channel == store.matched && key == SynthChannelEntity.input)
              ? value.copyWith(preset: id)
              : value,
      },
    );
    unawaited(_keep());
  }

  Future<void> savePreset(SynthChannelEntity channel) async {
    final id = await soundPresetsController.save(controls(channel));
    if (id != null) {
      _setPreset(channel, id);
    }
  }

  Future<void> overwritePreset(
    SynthChannelEntity channel,
    SoundPresetEntity preset,
  ) async {
    await soundPresetsController.overwrite(preset, controls(channel));
    _setPreset(channel, preset.id);
  }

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

  // The player's sound follows the channel's, or, when it was just brought
  // back from the last run, the channel follows the player's.
  Future<void> matchInput(
    SynthChannelEntity? channel, {
    bool keepInput = false,
  }) async {
    store.matched = channel;
    final state = store.state;
    if (channel == null ||
        state is! SoundStoreReadyState ||
        !state.channels.containsKey(channel)) {
      return;
    }
    final (from, to) = keepInput
        ? (SynthChannelEntity.input, channel)
        : (channel, SynthChannelEntity.input);
    final source = state.channel(from);
    for (final MapEntry(:key, :value) in source.controls.entries) {
      perform(to, ControlChange(key, value));
    }
    _setPreset(to, source.preset);
    if (source.current != state.channel(to).current) {
      await _loadSound(to, source.current);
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
    if (channel == SynthChannelEntity.input) {
      unawaited(_keep());
    }
  }

  // Those no longer asked for go once nothing plays them.
  Future<void> keepLoaded(Set<SoundEntity> sounds) async {
    final result = await soundRepository.keepLoaded(sounds);
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> chooseSoundFont({required String label}) =>
      _switchSoundFont(() => soundRepository.chooseSoundFont(label: label));

  Future<void> useSoundFont(String path) =>
      _switchSoundFont(() => soundRepository.useSoundFont(path));

  Future<void> _switchSoundFont(
    Future<Result<bool>> Function() choose,
  ) async {
    if (store.state is! SoundStoreReadyState || store.takingSoundFont) {
      return;
    }
    store.takingSoundFont = true;
    final Result<bool> chosen;
    try {
      chosen = await choose();
    } finally {
      store.takingSoundFont = false;
    }
    final listed = chosen.isSuccess && chosen.success
        ? await soundRepository.listSounds()
        : null;
    final recent = listed == null
        ? null
        : await soundRepository.recentSoundFonts();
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
    final yours = store.unread?.among(listed.success) ?? first;
    store.unread = null;
    final soundFonts = recent != null && recent.isSuccess
        ? recent.success
        : null;
    store.state = state.copyWith(
      sounds: listed.success,
      soundFonts: soundFonts,
      soundFont: soundFonts?.firstOrNull,
      failure: null,
    );
    await Future.wait([
      for (final MapEntry(:key, :value) in state.channels.entries)
        _loadSound(
          key,
          switch (value.instrument) {
            final instrument? => soundRepository.soundFor(instrument) ?? first,
            null => yours,
          },
        ),
    ]);
  }
}
