import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../app/app_dependencies.dart';
import '../devices/controllers/audio_output_controller.dart';
import '../devices/controllers/audio_output_store.dart';
import '../devices/controllers/midi_input_controller.dart';
import '../devices/controllers/midi_input_store.dart';
import '../metronome/controllers/metronome_controller.dart';
import '../metronome/controllers/metronome_store.dart';
import '../play_along/controllers/play_along_controller.dart';
import '../play_along/controllers/play_along_cursor_store.dart';
import '../play_along/controllers/play_along_store.dart';
import '../play_along/controllers/play_along_recent_store.dart';
import '../play_along/controllers/play_along_view_store.dart';
import '../midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import '../midi_shortcuts/controllers/midi_shortcuts_store.dart';
import '../sound_presets/controllers/sound_presets_controller.dart';
import '../sound_presets/controllers/sound_presets_store.dart';
import 'controllers/piano_controller.dart';
import 'controllers/piano_store.dart';
import 'controllers/piano_view_store.dart';
import 'pages/piano_page.dart';

class PianoRouteConfig extends AppRouteConfig {
  static const basePath = 'piano';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return PianoRoute();
  }
}

class PianoRoute extends AppRoute {
  PianoRoute();

  late final store = PianoStore();
  late final viewStore = PianoViewStore();
  late final midiShortcutsStore = MidiShortcutsStore();
  late final soundPresetsStore = SoundPresetsStore();
  late final midiInputStore = MidiInputStore();
  late final audioOutputStore = AudioOutputStore();
  late final metronomeStore = MetronomeStore();
  late final playAlongStore = PlayAlongStore();
  late final playAlongCursorStore = PlayAlongCursorStore();
  late final playAlongViewStore = PlayAlongViewStore();
  late final playAlongRecentStore = PlayAlongRecentStore();
  late final scoreViewStore = ScoreViewStore();
  late final scorePlaybackStore = ScorePlaybackStore();

  @override
  String toPath() => Uri(
    path: '/${PianoRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return PianoPage(
      controller: PianoController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        viewStore: viewStore,
        midiInputController: MidiInputController(
          AppDependencies.get(),
          store: midiInputStore,
        ),
        audioOutputController: AudioOutputController(
          AppDependencies.get(),
          store: audioOutputStore,
        ),
        metronomeController: MetronomeController(
          AppDependencies.get(),
          store: metronomeStore,
        ),
        soundPresetsController: SoundPresetsController(
          AppDependencies.get(),
          store: soundPresetsStore,
        ),
        midiShortcutsController: MidiShortcutsController(
          AppDependencies.get(),
          store: midiShortcutsStore,
        ),
        playAlongController: PlayAlongController(
          AppDependencies.get(),
          AppDependencies.get(),
          AppDependencies.get(),
          AppDependencies.get(),
          AppDependencies.get(),
          store: playAlongStore,
          cursor: playAlongCursorStore,
          viewStore: playAlongViewStore,
          recentStore: playAlongRecentStore,
          scoreView: ScoreViewController(
            store: scoreViewStore,
            playback: scorePlaybackStore,
          ),
        ),
      ),
    );
  }
}
