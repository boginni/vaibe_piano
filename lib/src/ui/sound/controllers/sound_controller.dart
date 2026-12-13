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

  // Starting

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

    store.state = SoundStoreState.ready(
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
    final readyState = store.readyState;
    if (readyState == null) {
      return;
    }
    for (final MapEntry(key: control, :value) in savedSound.controls.entries) {
      synthRepository.perform(
        readyState.playerChannel,
        ControlChange(control, value),
      );
    }
    _updateChannel(
      readyState.playerChannel,
      (player) => player.copyWith(
        controls: {...player.controls, ...savedSound.controls},
        preset: savedSound.preset,
      ),
    );
  }

  // SoundFonts

  Future<void> _loadSoundFonts() async {
    final soundFontsResult = await soundRepository.listSoundFontsByLastUsed();
    if (soundFontsResult.isFailure) {
      _showFailure(soundFontsResult.failure);
    }
    final readyState = store.readyState;
    if (readyState != null) {
      store.state = readyState.copyWith(soundFonts: soundFontsResult.success);
    }
  }

  Future<void> openLastUsedSoundFont() async {
    final lastUsedSoundFont = store.readyState?.lastUsedSoundFont;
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
    final readyState = store.readyState;
    if (readyState == null) {
      return;
    }
    final sounds = openedSoundFont.sounds;
    final playerSound =
        store.soundToRestore?.findIn(sounds) ?? openedSoundFont.defaultSound;
    store.soundToRestore = null;
    store.state = readyState.copyWith(
      sounds: sounds,
      openSoundFont: openedSoundFont.soundFont,
    );
    await Future.wait([
      _switchChannelSound(readyState.playerChannel, playerSound),
      for (final MapEntry(key: channel, value: part) in readyState.instruments)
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

  // Selecting a sound

  Future<void> selectPlayerSound(SoundEntity sound) async {
    final channel = store.matched ?? store.readyState?.playerChannel;
    if (channel != null) {
      await selectSound(channel, sound);
    }
  }

  Future<void> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  ) async {
    final readyState = store.readyState;
    if (readyState == null || readyState.channels[channel]?.current == sound) {
      return;
    }
    await Future.wait([
      _switchChannelSound(channel, sound),
      if (channel == store.matched)
        _switchChannelSound(readyState.playerChannel, sound),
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
      (current) => current.copyWith(loadingSound: newSound).released(),
    );

    final selectResult = await soundRepository.selectSound(channel, newSound);

    final loadingSound = store.readyState?.channels[channel]?.loadingSound;
    final anotherSoundWasPicked = loadingSound != newSound;
    if (anotherSoundWasPicked) {
      return;
    }
    if (selectResult.isFailure) {
      _updateChannel(
        channel,
        (current) => current.copyWith(loadingSound: null),
      );
      _showFailure(selectResult.failure);
    }
    _updateChannel(
      channel,
      (current) => current.copyWith(sound: newSound, loadingSound: null),
    );
    if (channel == store.readyState?.playerChannel) {
      unawaited(_savePlayerSound());
    }
  }

  // The instruments of the song open

  Future<void> setUpSongInstruments(
    List<ScoreInstrumentEntity> instruments,
  ) async {
    final readyState = store.readyState;
    if (readyState == null) {
      return;
    }
    final neededInstruments = {
      for (final instrument in instruments)
        SynthChannelEntity.part(instrument.part): instrument,
    };
    final removedChannels = {
      for (final MapEntry(key: channel, value: part) in readyState.instruments)
        if (neededInstruments[channel] != part.instrument) channel,
    };
    for (final channel in removedChannels) {
      synthRepository.release(channel);
      soundRepository.dropChannel(channel);
    }
    final remainingState = readyState.withoutChannels(removedChannels);
    final playerSound = readyState.player.sound;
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
    _updateChannel(channel, (current) => current.copyWith(muted: muted));
  }

  // Matching the player's sound to the instrument they play

  void setMatching(bool on) {
    store.matching = on;
    unawaited(_savePlayerSound());
  }

  void stopMatchingInstrument() => store.matched = null;

  Future<void> matchPlayerToInstrument(SynthChannelEntity instrument) async {
    store.matched = instrument;
    await _copySound(
      from: instrument,
      to: store.readyState?.playerChannel,
    );
  }

  Future<void> matchInstrumentToPlayer(SynthChannelEntity instrument) async {
    store.matched = instrument;
    await _copySound(
      from: store.readyState?.playerChannel,
      to: instrument,
    );
  }

  Future<void> _copySound({
    required SynthChannelEntity? from,
    required SynthChannelEntity? to,
  }) async {
    final source = store.readyState?.channels[from];
    final target = store.readyState?.channels[to];
    if (to == null || source == null || target == null) {
      return;
    }
    for (final MapEntry(key: control, :value) in source.controls.entries) {
      perform(to, ControlChange(control, value));
    }
    _setPreset(to, source.preset);
    if (source.current != target.current) {
      await _switchChannelSound(to, source.current);
    }
  }

  // Presets and controls

  void applyPreset(SynthChannelEntity channel, SoundPresetEntity preset) {
    for (final MapEntry(key: control, :value) in preset.controls.entries) {
      setControl(channel, control, value);
    }
    _setPreset(channel, preset.id);
  }

  void applyPlayerPreset(SoundPresetEntity preset) {
    final channel = store.matched ?? store.readyState?.playerChannel;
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
    _updateChannel(channel, (current) => current.copyWith(preset: presetId));
    final playerChannel = store.readyState?.playerChannel;
    if (playerChannel != null && channel == store.matched) {
      _updateChannel(
        playerChannel,
        (player) => player.copyWith(preset: presetId),
      );
    }
    unawaited(_savePlayerSound());
  }

  Map<SoundControlEnum, double> controls(SynthChannelEntity channel) =>
      store.readyState?.channels[channel]?.controls ??
      {
        for (final control in SoundControlEnum.values) control: control.initial,
      };

  void setControl(
    SynthChannelEntity channel,
    SoundControlEnum control,
    double value,
  ) {
    perform(channel, ControlChange(control, value));
    if (channel == store.matched) {
      performAsPlayer(ControlChange(control, value));
    }
  }

  void setPitchBend(SynthChannelEntity channel, double amount) =>
      perform(channel, PitchBend(amount));

  void setReverbAdded(bool added) => synthRepository.setReverbAdded(added);

  // Playing

  void performAsPlayer(MidiEvent event) {
    final readyState = store.readyState;
    if (readyState != null) {
      perform(readyState.playerChannel, event);
    }
  }

  void perform(SynthChannelEntity channel, MidiEvent event) {
    final readyState = store.readyState;
    if (readyState == null) {
      return;
    }
    final isMuted = readyState.channels[channel]?.muted ?? false;
    if (isMuted && event is NoteOn) {
      return;
    }
    synthRepository.perform(channel, event);
    store.state = readyState.after(channel, event);
    if (event is ControlChange && channel == readyState.playerChannel) {
      unawaited(_savePlayerSound());
    }
  }

  void startPreview(SynthChannelEntity channel) {
    for (final note in previewChord) {
      synthRepository.perform(channel, NoteOn(note, previewVelocity));
    }
  }

  void stopPreview(SynthChannelEntity channel) {
    for (final note in previewChord) {
      synthRepository.perform(channel, NoteOff(note));
    }
  }

  void releaseAll() {
    synthRepository.releaseAll();
    final readyState = store.readyState;
    if (readyState != null) {
      store.state = readyState.released();
    }
  }

  // Saving

  Future<void> _savePlayerSound() async {
    final player = store.readyState?.player;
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

  // Updating the store

  void _updateChannel(
    SynthChannelEntity channel,
    SoundChannelState Function(SoundChannelState current) update,
  ) {
    final readyState = store.readyState;
    final current = readyState?.channels[channel];
    if (readyState != null && current != null) {
      store.state = readyState.withChannel(channel, update(current));
    }
  }

  void _clearFailure() {
    final readyState = store.readyState;
    if (readyState != null) {
      store.state = readyState.copyWith(failure: null);
    }
  }

  Never _showFailure(Failure failure) {
    final readyState = store.readyState;
    if (readyState != null) {
      store.state = readyState.copyWith(failure: failure);
    }
    failure.throwError();
  }
}
