import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/opened_sound_font_entity.dart';
import '../../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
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
    this.previewChord = const [60, 64, 67, 72],
    this.previewVelocity = 0.8,
  });

  final SoundRepository soundRepository;
  final SynthRepository synthRepository;
  final SoundChoiceRepository soundChoiceRepository;
  final SoundStore store;
  final SoundPresetsController soundPresetsController;
  final List<int> previewChord;
  final double previewVelocity;

  Future<void> init() async {
    store.state = SoundStoreState.loading();

    await _startAudio();

    await Future.wait([
      _restoreSavedSound(),
      _loadSoundFonts(),
      soundPresetsController.init(),
    ]);
  }

  Future<void> _startAudio() async {
    final defaultSettingsResult = await soundRepository.startAudio();

    if (defaultSettingsResult.isFailure) {
      store.state = SoundStoreState.failure(defaultSettingsResult.failure);
      defaultSettingsResult.failure.throwError();
    }

    final defaultSettings = defaultSettingsResult.success;

    store.state = SoundStoreState.success(
      sounds: defaultSettings.sounds,
      playerSound: defaultSettings.playerSound,
      playerChannel: defaultSettings.playerChannel,
    );
  }

  Future<void> _restoreSavedSound() async {
    final savedSoundResult = await soundChoiceRepository.read();

    if (savedSoundResult.isFailure) {
      _showFailure(savedSoundResult.failure);
    }

    final savedSound = savedSoundResult.success;

    if (savedSound != null) {
      store.soundToRestore = savedSound;
      store.matching = savedSound.matching;
      _restoreControls(savedSound);
    }
  }

  void _restoreControls(SoundChoiceEntity savedSound) {
    final successState = store.successState;

    if (successState == null) {
      return;
    }

    for (final MapEntry(key: control, :value) in savedSound.controls.entries) {
      synthRepository.perform(
        successState.playerChannel,
        ControlChangeEvent(control, value),
      );
    }

    _updateChannel(
      successState.playerChannel,
      (player) => player.copyWith(
        controls: {...player.controls, ...savedSound.controls},
        preset: savedSound.preset,
      ),
    );
  }

  Future<void> _loadSoundFonts() async {
    final soundFontsResult = await soundRepository.listSoundFontsByLastUsed();

    if (soundFontsResult.isFailure) {
      _showFailure(soundFontsResult.failure);
    }

    final successState = store.successState;

    if (successState != null) {
      store.state = successState.copyWith(soundFonts: soundFontsResult.success);
    }
  }

  Future<void> openLastUsedSoundFont() async {
    final lastUsedSoundFont = store.successState?.lastUsedSoundFont;

    if (lastUsedSoundFont != null) {
      await openSoundFont(lastUsedSoundFont);
    }
  }

  Future<void> pickAndOpenSoundFont({required String label}) async {
    final pickResult = await soundRepository.pickSoundFontFile(label: label);

    if (pickResult.isFailure) {
      _showFailure(pickResult.failure);
    }

    final pickedSoundFont = pickResult.success;

    if (pickedSoundFont != null) {
      await openSoundFont(pickedSoundFont);
    }
  }

  Future<void> openSoundFont(SoundFontEntity soundFont) async {
    store.openingSoundFont = true;

    final openResult = await soundRepository.openSoundFont(soundFont);

    store.openingSoundFont = false;

    if (openResult.isFailure) {
      _showFailure(openResult.failure);
    }

    await _loadSoundFonts();
    await _useSoundsOf(openResult.success);
  }

  Future<void> _useSoundsOf(OpenedSoundFontEntity openedSoundFont) async {
    final successState = store.successState;

    if (successState == null) {
      return;
    }

    final sounds = openedSoundFont.sounds;
    final playerSound =
        store.soundToRestore?.findIn(sounds) ?? openedSoundFont.defaultSound;

    store.soundToRestore = null;
    store.state = successState.copyWith(
      sounds: sounds,
      openSoundFont: openedSoundFont.soundFont,
    );

    await Future.wait([
      _switchChannelSound(successState.playerChannel, playerSound),
      for (final MapEntry(key: channel, value: part)
          in successState.instruments)
        _switchChannelSound(
          channel,
          soundRepository.chooseSoundForInstrument(
            part.instrument!,
            playerSound: playerSound,
          ),
        ),
    ]);
  }

  Future<void> preloadSounds(Set<SoundEntity> sounds) async {
    final preloadResult = await soundRepository.preloadSounds(sounds);

    if (preloadResult.isFailure) {
      preloadResult.failure.throwError();
    }
  }

  Future<void> selectPlayerSound(SoundEntity sound) async {
    final channel = store.matched ?? store.successState?.playerChannel;

    if (channel != null) {
      await selectSound(channel, sound);
    }
  }

  Future<void> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  ) async {
    final successState = store.successState;

    if (successState == null ||
        successState.channels[channel]?.current == sound) {
      return;
    }

    await Future.wait([
      _switchChannelSound(channel, sound),
      if (channel == store.matched)
        _switchChannelSound(successState.playerChannel, sound),
    ]);
  }

  Future<void> _switchChannelSound(
    SynthChannelEntity channel,
    SoundEntity newSound,
  ) async {
    synthRepository.release(channel);
    _clearFailure();
    _updateChannel(
      channel,
      (channelState) =>
          channelState.copyWith(loadingSound: newSound).released(),
    );

    final selectResult = await soundRepository.selectSound(channel, newSound);

    final loadingSound = store.successState?.channels[channel]?.loadingSound;
    final anotherSoundWasPicked = loadingSound != newSound;

    if (anotherSoundWasPicked) {
      return;
    }

    if (selectResult.isFailure) {
      _updateChannel(
        channel,
        (channelState) => channelState.copyWith(loadingSound: null),
      );

      _showFailure(selectResult.failure);
    }

    _updateChannel(
      channel,
      (channelState) =>
          channelState.copyWith(sound: newSound, loadingSound: null),
    );

    if (channel == store.successState?.playerChannel) {
      unawaited(_savePlayerSound());
    }
  }

  Future<void> setUpSongInstruments(
    List<ScoreInstrumentEntity> instruments,
  ) async {
    final successState = store.successState;

    if (successState == null) {
      return;
    }

    final neededInstruments = {
      for (final instrument in instruments)
        SynthChannelEntity.part(instrument.part): instrument,
    };

    final removedChannels = {
      for (final MapEntry(key: channel, value: part)
          in successState.instruments)
        if (neededInstruments[channel] != part.instrument) channel,
    };

    for (final channel in removedChannels) {
      synthRepository.release(channel);
      soundRepository.dropChannel(channel);
    }

    final remainingState = successState.withoutChannels(removedChannels);
    final playerSound = successState.player.sound;
    final newChannels = {
      for (final MapEntry(key: channel, value: instrument)
          in neededInstruments.entries)
        if (!remainingState.channels.containsKey(channel))
          channel: SoundChannelState.initial(
            soundRepository.chooseSoundForInstrument(
              instrument,
              playerSound: playerSound,
            ),
            instrument: instrument,
          ),
    };

    store.state = remainingState.copyWith(
      channels: {...remainingState.channels, ...newChannels},
    );
    await Future.wait([
      for (final MapEntry(key: channel, value: part) in newChannels.entries)
        _switchChannelSound(channel, part.sound),
    ]);
  }

  void setMuted(SynthChannelEntity channel, {required bool muted}) {
    if (muted) {
      synthRepository.release(channel);
    }

    _updateChannel(
      channel,
      (channelState) => channelState.copyWith(muted: muted),
    );
  }

  void setMatching(bool on) {
    store.matching = on;
    unawaited(_savePlayerSound());
  }

  void stopMatchingInstrument() => store.matched = null;

  Future<void> matchPlayerToInstrument(SynthChannelEntity instrument) async {
    store.matched = instrument;
    await _copySound(
      from: instrument,
      to: store.successState?.playerChannel,
    );
  }

  Future<void> matchInstrumentToPlayer(SynthChannelEntity instrument) async {
    store.matched = instrument;
    await _copySound(
      from: store.successState?.playerChannel,
      to: instrument,
    );
  }

  Future<void> _copySound({
    required SynthChannelEntity? from,
    required SynthChannelEntity? to,
  }) async {
    final source = store.successState?.channels[from];

    final target = store.successState?.channels[to];

    if (to == null || source == null || target == null) {
      return;
    }

    for (final MapEntry(key: control, :value) in source.controls.entries) {
      perform(to, ControlChangeEvent(control, value));
    }

    _setPreset(to, source.preset);

    if (source.current != target.current) {
      await _switchChannelSound(to, source.current);
    }
  }

  void applyPreset(SynthChannelEntity channel, SoundPresetEntity preset) {
    for (final MapEntry(key: control, :value) in preset.controls.entries) {
      setControl(channel, control, value);
    }

    _setPreset(channel, preset.id);
  }

  void applyPlayerPreset(SoundPresetEntity preset) {
    final channel = store.matched ?? store.successState?.playerChannel;

    if (channel != null) {
      applyPreset(channel, preset);
    }
  }

  Future<void> savePreset(SynthChannelEntity channel) async {
    final savedPresetId = await soundPresetsController.save(controls(channel));

    if (savedPresetId != null) {
      _setPreset(channel, savedPresetId);
    }
  }

  Future<void> overwritePreset(
    SynthChannelEntity channel,
    SoundPresetEntity preset,
  ) async {
    await soundPresetsController.overwrite(preset, controls(channel));
    _setPreset(channel, preset.id);
  }

  void _setPreset(SynthChannelEntity channel, String? presetId) {
    _updateChannel(
      channel,
      (channelState) => channelState.copyWith(preset: presetId),
    );

    final playerChannel = store.successState?.playerChannel;

    if (playerChannel != null && channel == store.matched) {
      _updateChannel(
        playerChannel,
        (player) => player.copyWith(preset: presetId),
      );
    }

    unawaited(_savePlayerSound());
  }

  Map<SoundControlEnum, double> controls(SynthChannelEntity channel) =>
      store.successState?.channels[channel]?.controls ??
      {
        for (final control in SoundControlEnum.values) control: control.initial,
      };

  void setControl(
    SynthChannelEntity channel,
    SoundControlEnum control,
    double value,
  ) {
    perform(channel, ControlChangeEvent(control, value));

    if (channel == store.matched) {
      performAsPlayer(ControlChangeEvent(control, value));
    }
  }

  void setPitchBend(SynthChannelEntity channel, double amount) =>
      perform(channel, PitchBendEvent(amount));

  void setReverbAdded(bool added) => synthRepository.setReverbAdded(added);

  void performAsPlayer(MidiEvent event) {
    final successState = store.successState;

    if (successState != null) {
      perform(successState.playerChannel, event);
    }
  }

  void perform(SynthChannelEntity channel, MidiEvent event) {
    final successState = store.successState;

    if (successState == null) {
      return;
    }

    final isMuted = successState.channels[channel]?.muted ?? false;

    if (isMuted && event is NoteOnEvent) {
      return;
    }

    synthRepository.perform(channel, event);

    store.state = successState.after(channel, event);

    if (event is ControlChangeEvent && channel == successState.playerChannel) {
      unawaited(_savePlayerSound());
    }
  }

  void startPreview(SynthChannelEntity channel) {
    for (final note in previewChord) {
      synthRepository.perform(channel, NoteOnEvent(note, previewVelocity));
    }
  }

  void stopPreview(SynthChannelEntity channel) {
    for (final note in previewChord) {
      synthRepository.perform(channel, NoteOffEvent(note));
    }
  }

  void releaseAll() {
    synthRepository.releaseAll();
    final successState = store.successState;

    if (successState != null) {
      store.state = successState.released();
    }
  }

  Future<void> _savePlayerSound() async {
    final player = store.successState?.player;

    if (player == null) {
      return;
    }

    final soundToRestore = store.soundToRestore;
    final saveResult = await soundChoiceRepository.save(
      SoundChoiceEntity(
        soundId: soundToRestore?.soundId ?? player.sound.id,
        soundName: soundToRestore?.soundName ?? player.sound.name,
        controls: player.controls,
        preset: player.preset,
        matching: store.matching,
      ),
    );

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }
  }

  Future<void> flushPendingSave() async {
    final flushResult = await soundChoiceRepository.flush();

    if (flushResult.isFailure) {
      flushResult.failure.throwError();
    }
  }

  void _updateChannel(
    SynthChannelEntity channel,
    SoundChannelState Function(SoundChannelState current) update,
  ) {
    final successState = store.successState;
    final channelState = successState?.channels[channel];

    if (successState != null && channelState != null) {
      store.state = successState.withChannel(channel, update(channelState));
    }
  }

  void _clearFailure() {
    final successState = store.successState;

    if (successState != null) {
      store.state = successState.copyWith(failure: null);
    }
  }

  Never _showFailure(Failure failure) {
    final successState = store.successState;

    if (successState != null) {
      store.state = successState.copyWith(failure: failure);
    }

    failure.throwError();
  }
}
