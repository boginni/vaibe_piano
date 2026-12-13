import 'dart:async';

import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../metronome/controllers/metronome_controller.dart';
import '../../midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../sound/controllers/sound_store.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../../settings/controllers/settings_controller.dart';
import 'shell_song_controller.dart';

class ShellHotKeysController {
  const ShellHotKeysController({
    required this.midiShortcutsController,
    required this.soundController,
    required this.settingsController,
    required this.metronomeController,
    required this.playAlongController,
    required this.songController,
  });

  final MidiShortcutsController midiShortcutsController;
  final SoundController soundController;
  final SettingsController settingsController;
  final MetronomeController metronomeController;
  final PlayAlongController playAlongController;
  final ShellSongController songController;

  void run(MidiShortcutSlotEntity slot) {
    switch (slot) {
      case ActionSlotEntity(:final action):
        _runAction(action);
      case SoundSlotEntity(:final soundId):
        final shortcut = midiShortcutsController.store.state.shortcuts.sounds
            .where((s) => s.id == soundId)
            .firstOrNull;

        if (shortcut != null) {
          unawaited(_pickSound(shortcut));
        }
    }
  }

  void _runAction(MidiShortcutEnum action) => switch (action) {
    MidiShortcutEnum.startOver => unawaited(songController.startOver()),
    MidiShortcutEnum.playback => unawaited(songController.toggleListening()),
    MidiShortcutEnum.pause => songController.togglePause(),
    MidiShortcutEnum.back => playAlongController.runController.moveByBar(
      forward: false,
    ),
    MidiShortcutEnum.forward => playAlongController.runController.moveByBar(
      forward: true,
    ),
    MidiShortcutEnum.loopStart => _unlessLevel(
      playAlongController.runController.setLoopStart,
    ),
    MidiShortcutEnum.loopEnd => _unlessLevel(
      playAlongController.runController.setLoopEnd,
    ),
    MidiShortcutEnum.clearLoop => playAlongController.runController.clearLoop(),
    MidiShortcutEnum.slower => _changeSpeed(-1),
    MidiShortcutEnum.faster => _changeSpeed(1),
    MidiShortcutEnum.metronome => metronomeController.toggleRunning(),
  };

  /// A level has no loop.
  void _unlessLevel(void Function() act) {
    if (playAlongController.store.state case PlayAlongStoreSuccessState(
      level: null,
    )) {
      act();
    }
  }

  void _changeSpeed(int steps) {
    const speeds = PlayAlongViewStoreState.speeds;
    final speedIndex =
        speeds.indexOf(playAlongController.viewStore.state.speed) + steps;

    if (speedIndex >= 0 && speedIndex < speeds.length) {
      songController.setSpeed(speeds[speedIndex]);
    }
  }

  Future<void> _pickSound(SoundShortcutEntity shortcut) async {
    final sounds = soundController.store.successState?.sounds ?? const [];
    final sound = shortcut.among(sounds);
    final loading = sound == null
        ? null
        : soundController.selectPlayerSound(sound);

    final preset = soundController.soundPresetsController.store.presets
        .where((p) => p.id == shortcut.preset)
        .firstOrNull;

    if (preset != null) {
      soundController.applyPlayerPreset(preset);
    }

    await loading;
  }

  /// The hot keys' sounds, loaded ahead when the player wants them to change
  /// at once.
  Future<void> preloadSounds() async {
    final state = soundController.store.state;

    if (state is! SoundStoreSuccessState) {
      return;
    }

    await soundController.preloadSounds({
      if (settingsController.settings.keepSoundsLoaded)
        for (final shortcut
            in midiShortcutsController.store.state.shortcuts.sounds)
          ?shortcut.among(state.sounds),
    });
  }

  Future<void> setKeepSoundsLoaded(bool on) async {
    await settingsController.setKeepSoundsLoaded(on);
    await preloadSounds();
  }

  Future<void> changeSoundShortcut(SoundShortcutEntity shortcut) async {
    await midiShortcutsController.changeSound(shortcut);
    await preloadSounds();
  }

  Future<void> removeSoundShortcut(int id) async {
    await midiShortcutsController.removeSound(id);
    await preloadSounds();
  }

  Future<void> addSoundShortcut() async {
    final player = soundController.store.successState?.player;

    await midiShortcutsController.addSound(
      sound: player?.current,
      preset: player?.preset,
    );
    await preloadSounds();
  }

  Future<void> pickAndOpenSoundFont({required String label}) async {
    await soundController.pickAndOpenSoundFont(label: label);
    await preloadSounds();
  }

  Future<void> openSoundFont(SoundFontEntity soundFont) async {
    await soundController.openSoundFont(soundFont);
    await preloadSounds();
  }
}
