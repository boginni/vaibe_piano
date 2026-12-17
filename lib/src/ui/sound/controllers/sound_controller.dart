import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/opened_sound_font_entity.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import '../../sound_presets/controllers/sound_presets_controller.dart';
import 'sound_choice_controller.dart';
import 'sound_store.dart';

class SoundController {
  const SoundController(
    this.soundRepository,
    this.synthRepository, {
    required this.store,
    required this.soundPresetsController,
    required this.soundChoiceController,
    this.previewChord = const [60, 64, 67, 72],
    this.previewVelocity = 0.8,
  });

  final SoundRepository soundRepository;
  final SynthRepository synthRepository;
  final SoundStore store;
  final SoundPresetsController soundPresetsController;
  final SoundChoiceController soundChoiceController;
  final List<int> previewChord;
  final double previewVelocity;

  Future<void> init() async {
    store.state = SoundStoreState.loading();

    await _startAudio();

    await Future.wait([
      soundChoiceController.restore(),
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
    final inUseResult = await soundRepository.soundFontInUse();

    if (inUseResult.isFailure) {
      _showFailure(inUseResult.failure);
    }

    final soundFontInUse = inUseResult.success;

    if (soundFontInUse != null) {
      await openSoundFont(soundFontInUse);
    }
  }

  /// Picked, not opened: it is shown before it is added.
  Future<SoundFontEntity?> pickSoundFont({required String label}) async {
    final pickResult = await soundRepository.pickSoundFontFile(label: label);

    if (pickResult.isFailure) {
      _showFailure(pickResult.failure);
    }

    return pickResult.success;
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

  /// Only the synth piano is left: every channel goes back to the built-in
  /// sound.
  Future<void> closeSoundFont() async {
    final successState = store.successState;

    if (successState == null || successState.openSoundFont == null) {
      return;
    }

    final closeResult = await soundRepository.closeSoundFont();

    if (closeResult.isFailure) {
      _showFailure(closeResult.failure);
    }

    final defaults = closeResult.success;

    store.soundToRestore = null;
    store.state = successState.copyWith(
      sounds: defaults.sounds,
      openSoundFont: null,
    );

    await Future.wait([
      for (final channel in successState.channels.keys)
        _switchChannelSound(channel, defaults.playerSound),
    ]);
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

      for (final instrumentChannel in successState.instruments)
        _switchChannelSound(
          instrumentChannel.key,
          soundRepository.chooseSoundForInstrument(
            instrumentChannel.value.instrument!,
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

    final hasNothingToSwitch =
        successState == null ||
        successState.channels[channel]?.current == sound;

    if (hasNothingToSwitch) {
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
    store.updateChannel(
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
      store.updateChannel(
        channel,
        (channelState) => channelState.copyWith(loadingSound: null),
      );

      _showFailure(selectResult.failure);
    }

    store.updateChannel(
      channel,
      (channelState) =>
          channelState.copyWith(sound: newSound, loadingSound: null),
    );

    if (channel == store.successState?.playerChannel) {
      unawaited(soundChoiceController.save());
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

    final removedChannels = successState.instruments
        .where(
          (channelEntry) =>
              neededInstruments[channelEntry.key] !=
              channelEntry.value.instrument,
        )
        .map((channelEntry) => channelEntry.key)
        .toSet();

    for (final channel in removedChannels) {
      synthRepository.release(channel);
      soundRepository.dropChannel(channel);
    }

    final remainingState = successState.withoutChannels(removedChannels);
    final playerSound = successState.player.sound;
    final instrumentsToAdd = {...neededInstruments}
      ..removeWhere(
        (channel, _) => remainingState.channels.containsKey(channel),
      );
    final newChannels = {
      for (final instrumentToAdd in instrumentsToAdd.entries)
        instrumentToAdd.key: SoundChannelState.initial(
          soundRepository.chooseSoundForInstrument(
            instrumentToAdd.value,
            playerSound: playerSound,
          ),
          instrument: instrumentToAdd.value,
        ),
    };

    store.state = remainingState.copyWith(
      channels: {...remainingState.channels, ...newChannels},
    );
    await Future.wait([
      for (final newChannel in newChannels.entries)
        _switchChannelSound(newChannel.key, newChannel.value.sound),
    ]);
  }

  void setMuted(SynthChannelEntity channel, {required bool muted}) {
    if (muted) {
      synthRepository.release(channel);
    }

    store.updateChannel(
      channel,
      (channelState) => channelState.copyWith(muted: muted),
    );
  }

  void setMatching(bool on) {
    store.matching = on;
    unawaited(soundChoiceController.save());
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

    final hasNothingToCopy = to == null || source == null || target == null;

    if (hasNothingToCopy) {
      return;
    }

    source.controls.forEach((control, controlValue) {
      perform(to, ControlChangeEvent(control, controlValue));
    });

    _setPreset(to, source.preset);

    if (source.current != target.current) {
      await _switchChannelSound(to, source.current);
    }
  }

  void applyPreset(SynthChannelEntity channel, SoundPresetEntity preset) {
    preset.controls.forEach((control, controlValue) {
      setControl(channel, control, controlValue);
    });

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
    store.updateChannel(
      channel,
      (channelState) => channelState.copyWith(preset: presetId),
    );

    final playerChannel = store.successState?.playerChannel;

    if (playerChannel != null && channel == store.matched) {
      store.updateChannel(
        playerChannel,
        (player) => player.copyWith(preset: presetId),
      );
    }

    unawaited(soundChoiceController.save());
  }

  Map<SoundControlEnum, double> controls(SynthChannelEntity channel) =>
      store.successState?.channels[channel]?.controls ??
      {
        for (final control in SoundControlEnum.values) control: control.initial,
      };

  void setControl(
    SynthChannelEntity channel,
    SoundControlEnum control,
    double controlValue,
  ) {
    perform(channel, ControlChangeEvent(control, controlValue));

    if (channel == store.matched) {
      performAsPlayer(ControlChangeEvent(control, controlValue));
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
      unawaited(soundChoiceController.save());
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
