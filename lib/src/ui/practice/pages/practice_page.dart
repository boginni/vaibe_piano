import 'dart:typed_data';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:music_synth/music_synth.dart';
import 'package:flutter/services.dart';

import '../../../domain/dto/entities/play_along_note_entity.dart';
import '../../../domain/dto/entities/sound_entity.dart';
import '../../../domain/dto/entities/sound_control_enum.dart';
import '../../../domain/dto/entities/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/note_name.dart';
import '../../../domain/dto/entities/instrument_view_enum.dart';
import '../../../domain/dto/entities/piano_range.dart';
import '../../../domain/dto/entities/practice_layout_enum.dart';
import '../../../domain/dto/entities/practice_view_entity.dart';
import '../../../domain/dto/entities/practice_mode_enum.dart';
import '../../../domain/dto/entities/sheet_width_enum.dart';
import '../../../domain/dto/entities/song_view_enum.dart';
import '../../../domain/dto/entities/violin_position.dart';
import '../../../domain/dto/entities/score_instrument_entity.dart';
import '../../../domain/dto/entities/synth_channel_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../devices/components/audio_output_menu_component.dart';
import '../../devices/components/microphone_input_component.dart';
import '../../devices/components/microphone_pitch_settings_component.dart';
import '../../devices/components/microphone_tuner_component.dart';
import '../../devices/components/midi_input_component.dart';
import '../../input/components/computer_keyboard_map.dart';
import '../../input/components/held_notes_component.dart';
import '../../input/components/sustain_pedal_widget.dart';
import '../../instrument_view/components/instrument_view_component.dart';
import '../../instrument_view/components/piano_key_layout.dart';
import '../../metronome/components/metronome_component.dart';
import '../../midi_shortcuts/components/midi_shortcut_key_component.dart';
import '../../play_along/components/play_along_clock_component.dart';
import '../../play_along/components/play_along_failure_component.dart';
import '../../play_along/components/play_along_hands_component.dart';
import '../../play_along/components/play_along_fingering_component.dart';
import '../../play_along/components/play_along_practice_component.dart';
import '../../play_along/components/play_along_recent_component.dart';
import '../../play_along/components/play_along_sheet_component.dart';
import '../../play_along/components/play_along_transport_component.dart';
import '../../play_along/components/play_along_view_options_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../song_view/components/falling_notes_widget.dart';
import '../../sound/components/sound_controls_component.dart';
import '../../sound/components/sound_failure_component.dart';
import '../../sound/components/sound_loading_component.dart';
import '../../sound/components/sound_menu_component.dart';
import '../../sound/controllers/sound_store.dart';
import '../../sound_presets/components/sound_presets_component.dart';
import '../components/practice_layout_component.dart';
import '../components/practice_layout_picker_component.dart';
import '../components/practice_settings_section_component.dart';
import '../components/practice_side_panel_component.dart';
import '../components/practice_instrument_list_component.dart';
import '../../play_along/components/play_along_speed_component.dart';
import '../../play_along/components/play_along_song_details_component.dart';
import '../components/practice_views_component.dart';
import '../controllers/practice_controller.dart';

// The song bar on top, the song view and the instrument view in the middle,
// the status bar (inputs, notes played, sound) at the bottom, and the
// settings in a panel on the right that can stay open while playing.
class PracticePage extends StatefulWidget {
  const PracticePage({super.key, required this.controller});

  final PracticeController controller;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  PracticeController get controller => widget.controller;

  // Where practice is gets kept before the app quits.
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        await controller.playAlongController.keepPlace();
        return AppExitResponse.exit;
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      init();
    });
  }

  Future<void> init() async {
    final l10n = context.l10n;
    await controller.init(
      letterNames: l10n.c_d_e_f_g_a_b.split(','),
      solfegeNames: l10n.do_re_mi_fa_sol_la_si.split(','),
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    controller.dispose();
    super.dispose();
  }

  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is KeyRepeatEvent) {
      return KeyEventResult.handled;
    }
    final down = event is KeyDownEvent;
    final key = event.physicalKey;

    if (HardwareKeyboard.instance.isControlPressed) {
      final zoom = switch (event.logicalKey) {
        LogicalKeyboardKey.equal ||
        LogicalKeyboardKey.numpadAdd => controller.playAlongController.zoomIn,
        LogicalKeyboardKey.minus || LogicalKeyboardKey.numpadSubtract =>
          controller.playAlongController.zoomOut,
        LogicalKeyboardKey.digit0 => controller.playAlongController.resetZoom,
        _ => null,
      };
      if (zoom != null) {
        if (down) {
          zoom();
        }
        return KeyEventResult.handled;
      }
    }

    if (key == ComputerKeyboardMap.pedal) {
      controller.setPedal(pressed: down);
      return KeyEventResult.handled;
    }
    if (key == ComputerKeyboardMap.metronome) {
      if (down) {
        controller.metronomeController.toggle();
      }
      return KeyEventResult.handled;
    }
    final note = ComputerKeyboardMap.notes[key];
    if (note == null) {
      return KeyEventResult.ignored;
    }
    down ? controller.pressKey(note) : controller.releaseKey(note);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final playAlong = controller.playAlongController;
    return Scaffold(
      drawer: ValueListenableBuilder(
        valueListenable: playAlong.recentStore,
        builder: (context, recent, child) => PlayAlongRecentComponent(
          recent: recent,
          onOpenFile: () => controller.openSong(label: context.l10n.scores),
          onOpen: controller.openRecentSong,
          onForget: playAlong.forget,
        ),
      ),
      body: Focus(
        autofocus: true,
        onKeyEvent: onKey,
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PlaybackPanel(controller: controller),
                  Expanded(
                    child: Column(
                      children: [
                        _SongBar(controller: controller),
                        _ViewPanel(controller: controller),
                        _SheetPanel(controller: controller),
                        _MetronomePanel(controller: controller),
                        Expanded(
                          child: ListenableBuilder(
                            listenable: controller.viewStore,
                            builder: (context, child) =>
                                PracticeLayoutComponent(
                                  layout: controller.viewStore.view.layout,
                                  sideways:
                                      controller
                                          .viewStore
                                          .view
                                          .instrumentView ==
                                      InstrumentViewEnum.violin,
                                  song: _SongView(
                                    controller: controller,
                                    view: controller.viewStore.view,
                                  ),
                                  status: _Status(controller: controller),
                                  instrument: _InstrumentView(
                                    controller: controller,
                                    view: controller
                                        .viewStore
                                        .view
                                        .instrumentView,
                                  ),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SettingsPanel(controller: controller),
                ],
              ),
            ),
            const Divider(height: 1),
            _StatusBar(controller: controller),
          ],
        ),
      ),
    );
  }
}

// The song and how it goes; with none open, how to open one.
class _SongBar extends StatelessWidget {
  const _SongBar({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final playAlong = controller.playAlongController;
    final metronome = controller.metronomeController;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              tooltip: l10n.recent_songs,
              onPressed: Scaffold.of(context).openDrawer,
              icon: const Icon(Icons.history),
            ),
          ),
          IconButton(
            tooltip: l10n.open_a_song,
            onPressed: () => controller.openSong(label: l10n.scores),
            icon: const Icon(Icons.library_music_outlined),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([
              playAlong.store,
              controller.viewStore,
            ]),
            builder: (context, child) =>
                playAlong.store.state is PlayAlongStoreReadyState
                ? IconButton(
                    tooltip: l10n.playback,
                    isSelected: controller.viewStore.playbackPanelOpen,
                    onPressed: controller.togglePlaybackPanel,
                    icon: const Icon(Icons.queue_music_outlined),
                    selectedIcon: const Icon(Icons.queue_music),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                playAlong.store,
                controller.viewStore,
                metronome.store,
              ]),
              builder: (context, child) => switch (playAlong.store.state) {
                PlayAlongStoreReadyState(:final song, :final listening) &&
                    final state =>
                  PlayAlongTransportComponent(
                    song: song,
                    // The song panel says it already.
                    showTitle: !controller.viewStore.playbackPanelOpen,
                    finished: state.finished,
                    listening: listening,
                    metronomeFollows: metronome.following,
                    loopStart: state.loopStart,
                    loopEnd: state.loopEnd,
                    onListen: controller.toggleListening,
                    onMetronome: controller.toggleMetronomeSync,
                    onLoopStart: playAlong.setLoopStart,
                    onLoopEnd: playAlong.setLoopEnd,
                    onClearLoop: playAlong.clearLoop,
                    onExport: (export) async {
                      final copied = l10n.copied_paste_it_where_you_like;
                      final messenger = ScaffoldMessenger.of(context);
                      await playAlong.exportLoop(export);
                      messenger.showSnackBar(SnackBar(content: Text(copied)));
                    },
                    onStartOver: playAlong.startOver,
                    onClose: controller.closeSong,
                  ),
                _ => Text(
                  l10n.no_song_open,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              },
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([
              controller.viewStore,
              metronome.store,
              controller.playAlongController.store,
            ]),
            builder: (context, child) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.view,
                  isSelected: controller.viewStore.viewPanelOpen,
                  onPressed: controller.toggleViewPanel,
                  icon: const Icon(Icons.visibility_outlined),
                  selectedIcon: const Icon(Icons.visibility),
                ),
                if (controller.playAlongController.store.state
                    is PlayAlongStoreReadyState)
                  IconButton(
                    tooltip: l10n.sheet,
                    isSelected: controller.viewStore.sheetPanelOpen,
                    onPressed: controller.toggleSheetPanel,
                    icon: const Icon(Icons.article_outlined),
                    selectedIcon: const Icon(Icons.article),
                  ),
                IconButton(
                  tooltip: l10n.metronome,
                  isSelected: controller.viewStore.metronomeOpen,
                  onPressed: controller.toggleMetronome,
                  // A running metronome is seen with its panel shut.
                  icon: Badge(
                    isLabelVisible: metronome.store.running,
                    smallSize: 8,
                    child: const Icon(Icons.av_timer),
                  ),
                ),
                _SettingsButton(controller: controller),
                IconButton(
                  tooltip: l10n.practice,
                  isSelected: controller.viewStore.practicePanelOpen,
                  onPressed: controller.togglePracticePanel,
                  icon: const Icon(Icons.piano_outlined),
                  selectedIcon: const Icon(Icons.piano),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// What holds whatever is played and practised: today the output device,
// kept for the next runs. In a dialog, as it is seldom changed.
class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.controller});

  final PracticeController controller;

  static Future<void> open(
    BuildContext context,
    PracticeController controller,
  ) {
    final audioOutput = controller.audioOutputController;
    return showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.settings),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(l10n.output_device, style: context.textTheme.labelLarge),
                ListenableBuilder(
                  listenable: audioOutput.store,
                  builder: (context, child) => AudioOutputMenuComponent(
                    outputs: audioOutput.store.outputs,
                    selected: audioOutput.store.selected,
                    failure: audioOutput.store.failure,
                    onOpen: audioOutput.store.listed
                        ? audioOutput.refresh
                        : null,
                    onSelect: audioOutput.store.listed
                        ? controller.selectOutput
                        : null,
                  ),
                ),
                Text(
                  l10n.the_output_chosen_is_kept_for_the_next_time,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.settings,
    onPressed: () => open(context, controller),
    icon: const Icon(Icons.settings_outlined),
  );
}

// How the song and the instrument are shown, under the song bar as the
// metronome is: one row.
class _ViewPanel extends StatelessWidget {
  const _ViewPanel({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final playAlong = controller.playAlongController;
    return ListenableBuilder(
      listenable: Listenable.merge([controller.viewStore, playAlong.store]),
      builder: (context, child) {
        final view = controller.viewStore.view;
        final hasSong = playAlong.store.state is PlayAlongStoreReadyState;
        return _DropPanel(
          open: controller.viewStore.viewPanelOpen,
          children: [
            PracticeViewsComponent(
              songView: view.songView,
              instrumentView: view.instrumentView,
              onSongView: controller.setSongView,
              onInstrumentView: controller.setInstrumentView,
              hasSong: hasSong,
            ),
            PracticeLayoutPickerComponent(
              layout: view.layout,
              onSelect: controller.setLayout,
              hasSong: hasSong,
            ),
          ],
        );
      },
    );
  }
}

// How the sheet is shown, with a song open: its width, staves, cursor, note
// names, zoom and fingering, in one row.
class _SheetPanel extends StatelessWidget {
  const _SheetPanel({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final playAlong = controller.playAlongController;
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.viewStore,
        playAlong.store,
        playAlong.viewStore,
      ]),
      builder: (context, child) {
        final song = playAlong.store.state;
        final sheet = playAlong.viewStore.state;
        return _DropPanel(
          open:
              controller.viewStore.sheetPanelOpen &&
              song is PlayAlongStoreReadyState,
          children: [
            if (song is PlayAlongStoreReadyState) ...[
              SegmentedButton<SheetWidthEnum>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: [
                  ButtonSegment(
                    value: SheetWidthEnum.page,
                    icon: const Icon(Icons.description_outlined),
                    label: Text(context.l10n.page),
                  ),
                  ButtonSegment(
                    value: SheetWidthEnum.wide,
                    icon: const Icon(Icons.crop_landscape),
                    label: Text(context.l10n.wide),
                  ),
                  ButtonSegment(
                    value: SheetWidthEnum.expand,
                    icon: const Icon(Icons.open_in_full),
                    label: Text(context.l10n.expand),
                  ),
                ],
                selected: {controller.viewStore.view.sheetWidth},
                onSelectionChanged: (s) => controller.setSheetWidth(s.first),
              ),
              PlayAlongViewOptionsComponent(
                view: sheet,
                onShowHands: playAlong.showHands,
                onNoteNames: playAlong.setNoteNames,
                onNaming: playAlong.setNaming,
                onHorizontal: playAlong.setHorizontal,
                onFollow: playAlong.setFollow,
                onTrace: playAlong.setTrace,
                onZoomIn: playAlong.zoomIn,
                onZoomOut: playAlong.zoomOut,
                onResetZoom: playAlong.resetZoom,
              ),
              PlayAlongFingeringComponent(
                shown: sheet.fingering,
                hasFingering: song.hasFingering,
                explain: sheet.fingeringExplanation,
                onShown: playAlong.setFingering,
                onExplain: playAlong.setFingeringExplanation,
                onAsk: playAlong.askFingering,
                onPaste: playAlong.pasteFingering,
                onRetry: playAlong.copyFingeringRetry,
                onClear: playAlong.clearFingering,
              ),
            ],
          ],
        );
      },
    );
  }
}

// A row of options sliding down under the song bar.
class _DropPanel extends StatelessWidget {
  const _DropPanel({required this.open, required this.children});

  final bool open;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: const Duration(milliseconds: 200),
    alignment: Alignment.topCenter,
    child: !open
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Align(
              alignment: Alignment.topLeft,
              child: Wrap(
                spacing: 24,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: children,
              ),
            ),
          ),
  );
}

class _MetronomePanel extends StatelessWidget {
  const _MetronomePanel({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final metronome = controller.metronomeController;
    return ListenableBuilder(
      listenable: controller.viewStore,
      builder: (context, child) => AnimatedSize(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.topCenter,
        child: !controller.viewStore.metronomeOpen
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: ListenableBuilder(
                  listenable: metronome.store,
                  builder: (context, child) => MetronomeComponent(
                    settings: metronome.store.settings,
                    running: metronome.store.running,
                    beat: metronome.store.beat,
                    onToggle: metronome.toggle,
                    onBpm: metronome.setBpm,
                    onBeatsPerBar: metronome.setBeatsPerBar,
                    onSound: metronome.setSound,
                    onVolume: metronome.setVolume,
                  ),
                ),
              ),
      ),
    );
  }
}

// How you practise: your input and sound, and with a song open the parts
// you play and how the song helps. Beside what is played, so it
// can be changed while playing.
class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final midiInput = controller.midiInputController;
    final shortcuts = controller.midiShortcutsController;
    return ListenableBuilder(
      listenable: controller.viewStore,
      builder: (context, child) => PracticeSidePanelComponent(
        open: controller.viewStore.practicePanelOpen,
        left: false,
        title: l10n.practice,
        closeTooltip: l10n.close_the_practice_panel,
        onClose: controller.togglePracticePanel,
        children: [
          PracticeSettingsSectionComponent(
            icon: Icons.input,
            title: l10n.input,
            children: [
              ListenableBuilder(
                listenable: midiInput.store,
                builder: (context, child) => MidiInputComponent(
                  status: midiInput.store.status,
                  failure: midiInput.store.failure,
                  onConnect: midiInput.connect,
                  onDisconnect: midiInput.disconnect,
                ),
              ),
              ListenableBuilder(
                listenable: controller.microphoneInputController.store,
                builder: (context, child) {
                  final microphone = controller.microphoneInputController;
                  final mic = microphone.store;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (mic.listening)
                        ListenableBuilder(
                          listenable: microphone.tunerStore,
                          builder: (context, child) => MicrophoneTunerComponent(
                            pitch: microphone.tunerStore.pitch,
                          ),
                        ),
                      MicrophoneInputComponent(
                        listening: mic.listening,
                        starting: mic.starting,
                        failure: mic.failure,
                        onListening: (on) =>
                            controller.setMicrophone(listening: on),
                        microphones: mic.microphones,
                        selected: mic.selected,
                        onOpen: microphone.refresh,
                        onSelect: controller.selectMicrophone,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: microphone.togglePitchSettings,
                          icon: Icon(
                            mic.pitchSettingsOpen
                                ? Icons.expand_less
                                : Icons.tune,
                            size: 18,
                          ),
                          label: Text(l10n.pitch_detection),
                        ),
                      ),
                      if (mic.pitchSettingsOpen)
                        MicrophonePitchSettingsComponent(
                          settings: mic.pitchSettings,
                          onChanged: microphone.setPitchSettings,
                        ),
                    ],
                  );
                },
              ),
              Text(
                l10n.use_a_on_your_computer_keyboard,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Expanded(child: Text(l10n.start_over_key)),
                  ValueListenableBuilder(
                    valueListenable: shortcuts.store,
                    builder: (context, keys, child) => MidiShortcutKeyComponent(
                      keyName: switch (keys.keys[MidiShortcutEnum.startOver]) {
                        final note? => NoteName.letter(note),
                        null => null,
                      },
                      learning: keys.learning == MidiShortcutEnum.startOver,
                      onLearn: () =>
                          shortcuts.learn(MidiShortcutEnum.startOver),
                      onClear: () =>
                          shortcuts.clear(MidiShortcutEnum.startOver),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(),
          PracticeSettingsSectionComponent(
            icon: Icons.volume_up_outlined,
            title: l10n.sound,
            children: [
              Text(
                l10n.how_the_notes_you_play_sound,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              _MatchInstrument(controller: controller),
            ],
          ),
          _YourParts(controller: controller),
        ],
      ),
    );
  }
}

// What plays and what is heard: the inputs, the notes held, the pedal and
// the sound. The sound opens the settings.
// Practising live: the notes in time of those due so far, and the wrong
// ones.
class _LiveScore extends StatelessWidget {
  const _LiveScore({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final playAlong = controller.playAlongController;
    return ListenableBuilder(
      listenable: Listenable.merge([playAlong.store, playAlong.viewStore]),
      builder: (context, child) {
        final state = playAlong.store.state;
        if (state is! PlayAlongStoreReadyState ||
            state.listening ||
            playAlong.viewStore.state.mode != PracticeModeEnum.live) {
          return const SizedBox.shrink();
        }
        final live = state.live;
        return Text(
          context.l10n.x_of_y_in_time_z_wrong(
            live.inTime,
            live.judged,
            live.wrong,
          ),
          style: context.textTheme.titleSmall,
        );
      },
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final midiInput = controller.midiInputController;
    final audioOutput = controller.audioOutputController;
    final sound = controller.soundController;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: midiInput.store,
              builder: (context, child) => MidiInputComponent(
                status: midiInput.store.status,
                failure: midiInput.store.failure,
                onConnect: midiInput.connect,
                onDisconnect: midiInput.disconnect,
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: controller.heldNotesStore,
            builder: (context, held, child) => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Text(
                  (held.notes.toList()..sort()).map(NoteName.letter).join(' '),
                  style: context.textTheme.titleSmall?.copyWith(
                    color: context.colorScheme.primary,
                  ),
                ),
                if (held.pedalDown) const SustainPedalWidget(pressed: true),
                _LiveScore(controller: controller),
                ListenableBuilder(
                  listenable: controller.microphoneInputController.store,
                  builder: (context, child) =>
                      controller.microphoneInputController.store.listening
                      ? Tooltip(
                          message: l10n.listening_to_the_microphone,
                          child: Icon(
                            Icons.mic,
                            size: 18,
                            color: context.colorScheme.primary,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ListenableBuilder(
            listenable: Listenable.merge([sound.store, audioOutput.store]),
            builder: (context, child) {
              final name = switch (sound.store.state) {
                SoundStoreReadyState(:final channels) =>
                  channels[SynthChannelEntity.input]!.current.label(context),
                SoundStoreLoadingState() => l10n.loading_sounds,
                _ => '–',
              };
              final output =
                  audioOutput.store.selected?.name ?? l10n.system_default;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: controller.togglePracticePanel,
                    icon: const Icon(Icons.piano, size: 18),
                    label: Text(name),
                  ),
                  TextButton.icon(
                    onPressed: () => _SettingsButton.open(context, controller),
                    icon: const Icon(Icons.speaker_outlined, size: 18),
                    label: Text(output),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// What takes the space when no song does: how the sound is doing (loading,
// or a problem it plays through), then the notes played or how to play.
class _Status extends StatelessWidget {
  const _Status({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final midiInput = controller.midiInputController;
    // A short window may not fit it all: it scrolls rather than overflow.
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          ValueListenableBuilder(
            valueListenable: controller.soundController.store,
            builder: (context, state, child) => switch (state) {
              SoundStoreInitialState() ||
              SoundStoreReadyState(failure: null) => const SizedBox.shrink(),
              SoundStoreLoadingState() => const SoundLoadingComponent(),
              SoundStoreFailureState(:final failure) ||
              SoundStoreReadyState(:final failure?) => SoundFailureComponent(
                failure: failure,
              ),
            },
          ),
          ListenableBuilder(
            listenable: Listenable.merge([
              controller.heldNotesStore,
              midiInput.store,
              controller.microphoneInputController.store,
              controller.viewStore,
            ]),
            builder: (context, child) => HeldNotesComponent(
              notes: controller.heldNotesStore.state.notes,
              hints: [
                if (midiInput.store.status.connected case final device?)
                  l10n.play_on_x(device.name),
                if (controller.microphoneInputController.store.listening)
                  l10n.play_near_the_microphone,
                if (controller.viewStore.view.layout != PracticeLayoutEnum.song)
                  controller.viewStore.view.instrumentView ==
                          InstrumentViewEnum.violin
                      ? l10n.click_the_strings_on_the_left
                      : l10n.click_the_keys_below,
                l10n.use_a_on_your_computer_keyboard,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SongView extends StatelessWidget {
  const _SongView({required this.controller, required this.view});

  final PracticeController controller;
  final PracticeViewEntity view;

  @override
  Widget build(BuildContext context) {
    final playAlong = controller.playAlongController;
    final violin = view.instrumentView == InstrumentViewEnum.violin;
    return ValueListenableBuilder(
      valueListenable: playAlong.store,
      builder: (context, song, child) => switch (song) {
        // Without a song, the notes played rise from the instrument.
        // Whatever the song view: there is no song to show.
        PlayAlongStoreInitialState() when violin => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: _NoteLanes.violinWidth,
              child: _NoteLanes.rising(controller: controller, violin: true),
            ),
            Expanded(
              child: Center(child: _Status(controller: controller)),
            ),
          ],
        ),
        PlayAlongStoreInitialState() => Stack(
          fit: StackFit.expand,
          children: [
            _NoteLanes.rising(controller: controller, violin: violin),
            Center(child: _Status(controller: controller)),
          ],
        ),
        PlayAlongStoreLoadingState() => const Center(
          child: CircularProgressIndicator(),
        ),
        PlayAlongStoreFailureState(:final failure) => Center(
          child: PlayAlongFailureComponent(
            failure: failure,
            onClose: controller.closeSong,
          ),
        ),
        PlayAlongStoreReadyState() => PlayAlongClockComponent(
          onAdvance: controller.advancePlayAlong,
          child: _readyView(song, violin: violin),
        ),
      },
    );
  }

  Widget _readyView(PlayAlongStoreReadyState song, {required bool violin}) {
    final playAlong = controller.playAlongController;
    final sheet = PlayAlongSheetComponent(
      scoreView: playAlong.scoreView,
      playhead: playAlong.cursor,
      parts: song.song.parts,
      onSeek: playAlong.seek,
      traces: playAlong.traces.sheet,
      loopStart: song.loopStart,
      loopEnd: song.loopEnd,
      maxWidth: view.sheetWidth.maxWidth,
    );
    final falling = _NoteLanes.falling(
      controller: controller,
      song: song,
      violin: violin,
    );
    return switch (view.songView) {
      SongViewEnum.sheet => sheet,
      // Beside the fingerboard, in a narrow column of a lane per string.
      SongViewEnum.falling when violin => Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(width: _NoteLanes.violinWidth, child: falling),
      ),
      SongViewEnum.falling => falling,
      // The fingerboard is down the left: the sheet goes on the right. The
      // keyboard is along the bottom: the sheet goes above.
      SongViewEnum.fallingAndSheet when violin => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: _NoteLanes.violinWidth, child: falling),
          Expanded(child: sheet),
        ],
      ),
      SongViewEnum.fallingAndSheet => Column(
        children: [
          Expanded(flex: 2, child: sheet),
          Expanded(flex: 3, child: falling),
        ],
      ),
    };
  }
}

// The notes as bars over the instrument's lanes (the keys, or the strings
// with their tapes): the song's falling onto it, in their instrument's color
// (faded when you don't play it); without a song, the ones played rising.
class _NoteLanes extends StatelessWidget {
  const _NoteLanes.falling({
    required this.controller,
    required PlayAlongStoreReadyState this.song,
    required this.violin,
  });

  const _NoteLanes.rising({required this.controller, required this.violin})
    : song = null;

  // Quarter notes ahead while falling, seconds behind while rising.
  static const _ahead = 8.0;
  static const _behind = 4.0;

  // The violin's badges are large, to read at a glance: half the time on
  // screen keeps consecutive notes twice as far apart.
  double get _aheadHere => violin ? _ahead / 2 : _ahead;
  double get _behindHere => violin ? _behind / 2 : _behind;

  final PracticeController controller;
  final PlayAlongStoreReadyState? song;
  final bool violin;

  // With the microphone on, what it hears sits under the violin's lanes:
  // the note played next to the notes coming.
  @override
  Widget build(BuildContext context) {
    final lanes = _lanes(context);
    if (!violin) {
      return lanes;
    }
    final microphone = controller.microphoneInputController;
    return ListenableBuilder(
      listenable: microphone.store,
      builder: (context, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: lanes),
          if (microphone.store.listening)
            ListenableBuilder(
              listenable: microphone.tunerStore,
              builder: (context, child) => MicrophoneTunerComponent(
                pitch: microphone.tunerStore.pitch,
                compact: true,
              ),
            ),
        ],
      ),
    );
  }

  Widget _lanes(BuildContext context) {
    final colors = context.instrumentColors;
    final primary = context.colorScheme.primary;
    final secondary = context.colorScheme.secondary;
    final song = this.song;
    if (song == null) {
      final trail = controller.noteTrailStore;
      return FallingNotesWidget(
        rising: true,
        markers: violin,
        window: _behindHere,
        wake: trail,
        idle: () => trail.still(_behindHere),
        now: () => trail.now,
        notes: () => [
          for (final entry in trail.notes)
            FallingNoteSpan(
              note: entry.note,
              start: entry.start,
              end: entry.end,
              color: primary,
              label: _label(entry.note),
            ),
        ],
        lane: violin ? _violinLane : _pianoLane,
        guides: violin ? _violinGuides : _pianoGuides,
      );
    }
    final cursor = controller.playAlongController.cursor;
    final index = {
      for (final (i, instrument) in song.song.instruments.indexed)
        instrument.part: i,
    };
    // In playback, each instrument in its color; while you practise, your
    // notes by hand (the right in primary, the left in secondary), the rest
    // in their instrument's color, faded.
    // Practising live, a note gone by unplayed in the error color.
    final error = context.colorScheme.error;
    Color color(PlayAlongNoteEntity n) {
      if (song.listening || !song.parts.contains(n.part)) {
        return colors.of(index[n.part] ?? 0);
      }
      if (song.live.missed.contains((n.start, n.note))) {
        return error;
      }
      return n.left && !n.right ? secondary : primary;
    }

    return FallingNotesWidget(
      markers: violin,
      window: _aheadHere,
      now: () => cursor.quarters,
      notes: () {
        final now = cursor.quarters;
        return [
          for (final n in song.notes)
            if (n.end > now && n.start < now + _aheadHere)
              FallingNoteSpan(
                note: n.note,
                start: n.start,
                end: n.end,
                color: color(n),
                faded: !song.parts.contains(n.part),
                label: _label(n.note),
              ),
        ];
      },
      lane: violin ? _violinLane : _pianoLane,
      guides: violin ? _violinGuides : _pianoGuides,
    );
  }

  // On the violin, the tape it is played at.
  String? _label(int note) => violin ? ViolinPosition.of(note)?.label : null;

  static ({double left, double width})? _pianoLane(int note, double width) {
    if (!PianoRange.contains(note)) {
      return null;
    }
    final key = PianoKeyLayout(Size(width, 1)).keyRect(note);
    return (left: key.left, width: key.width);
  }

  // A line at each C.
  static List<double> _pianoGuides(double width) {
    final keys = PianoKeyLayout(Size(width, 1));
    return [
      for (final note in keys.whiteNotes)
        if (note % 12 == 0) keys.whiteRect(note).left,
    ];
  }

  // Four lanes, one per string: narrow, the badges carry the fingers.
  static const violinWidth = 4 * 60.0;

  // A lane per string, G to E.
  static ({double left, double width})? _violinLane(int note, double width) {
    final position = ViolinPosition.of(note);
    if (position == null) {
      return null;
    }
    final lane = width / 4;
    return (left: lane * position.string, width: lane);
  }

  static List<double> _violinGuides(double width) => [
    for (var string = 0; string < 4; string++) width / 4 * (string + 0.5),
  ];
}

class _InstrumentView extends StatelessWidget {
  const _InstrumentView({required this.controller, required this.view});

  final PracticeController controller;
  final InstrumentViewEnum view;

  // Each note the song holds in the color of the instrument playing it.
  static Map<int, Color> _noteColors(
    BuildContext context,
    List<ScoreInstrumentEntity> instruments,
    Map<int, String> parts,
  ) {
    if (parts.isEmpty) {
      return const {};
    }
    final colors = context.instrumentColors;
    final index = {
      for (final (i, instrument) in instruments.indexed) instrument.part: i,
    };
    return {
      for (final MapEntry(:key, :value) in parts.entries)
        if (index[value] case final i?) key: colors.of(i),
    };
  }

  @override
  Widget build(BuildContext context) {
    final playAlong = controller.playAlongController;
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.heldNotesStore,
        playAlong.store,
        playAlong.viewStore,
      ]),
      builder: (context, child) {
        final song = playAlong.store.state;
        return InstrumentViewComponent(
          view: view,
          notes: controller.heldNotesStore.state.notes,
          expectedNotes: switch (song) {
            PlayAlongStoreReadyState() => song.expectedNotes,
            _ => const {},
          },
          wrongNotes: switch (song) {
            PlayAlongStoreReadyState() => song.wrongNotes,
            _ => const {},
          },
          fingers: switch (song) {
            PlayAlongStoreReadyState()
                when playAlong.viewStore.state.fingering =>
              song.expectedFingers,
            _ => const {},
          },
          noteColors: switch (song) {
            PlayAlongStoreReadyState(song: final open) => _noteColors(
              context,
              open.instruments,
              controller.heldNotesStore.state.parts,
            ),
            _ => const {},
          },
          onNoteDown: controller.pressKey,
          onNoteUp: controller.releaseKey,
        );
      },
    );
  }
}

// A channel's sound, picked from the SoundFont's or the synth piano.
class _SoundMenu extends StatelessWidget {
  const _SoundMenu({required this.controller, required this.channel});

  final PracticeController controller;
  final SynthChannelEntity channel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sound = controller.soundController;
    return ListenableBuilder(
      listenable: sound.store,
      builder: (context, child) {
        final state = sound.store.state;
        final ready = state is SoundStoreReadyState
            ? state.channels[channel]
            : null;
        return SoundMenuComponent(
          sounds: state is SoundStoreReadyState ? state.sounds : const [],
          current: ready?.current,
          loading: ready?.loadingSound != null,
          onSelect: ready == null
              ? null
              : (choice) => sound.selectSound(channel, choice),
          onChooseSoundFont: ready == null
              ? null
              : () => sound.chooseSoundFont(label: l10n.soundfonts),
        );
      },
    );
  }
}

// Opens a dialog with a channel's controls (volume, filter, effects, pitch
// bend) and presets: seldom changed, so out of the way.
class _SoundControlsButton extends StatelessWidget {
  const _SoundControlsButton({
    required this.controller,
    required this.channel,
    required this.title,
  });

  final PracticeController controller;
  final SynthChannelEntity channel;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextButton.icon(
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Expanded(child: Text(title)),
              _PreviewButton(controller: controller, channel: channel),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 520,
              child: _SoundControls(controller: controller, channel: channel),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
      icon: const Icon(Icons.tune),
      label: Text(l10n.sound_controls),
    );
  }
}

// Sounds a chord while pressed and lets go when released, even if the
// pointer leaves the button.
class _PreviewButton extends StatelessWidget {
  const _PreviewButton({required this.controller, required this.channel});

  final PracticeController controller;
  final SynthChannelEntity channel;

  @override
  Widget build(BuildContext context) {
    final sound = controller.soundController;
    return Tooltip(
      message: context.l10n.plays_a_c_major_chord_while_held,
      child: Listener(
        onPointerDown: (_) => sound.preview(channel, down: true),
        onPointerUp: (_) => sound.preview(channel, down: false),
        onPointerCancel: (_) => sound.preview(channel, down: false),
        child: FilledButton.tonalIcon(
          onPressed: () {},
          icon: const Icon(Icons.play_arrow),
          label: Text(context.l10n.hold_to_preview),
        ),
      ),
    );
  }
}

class _SoundControls extends StatelessWidget {
  const _SoundControls({required this.controller, required this.channel});

  final PracticeController controller;
  final SynthChannelEntity channel;

  @override
  Widget build(BuildContext context) {
    final sound = controller.soundController;
    final presets = sound.soundPresetsController;
    return ListenableBuilder(
      listenable: Listenable.merge([sound.store, presets.store]),
      builder: (context, child) {
        final state = sound.store.state;
        final ready = state is SoundStoreReadyState
            ? state.channels[channel]
            : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            SoundControlsComponent(
              controls: ready?.controls ?? const {},
              pitchBend: ready?.pitchBend ?? 0,
              onControl: ready == null
                  ? null
                  : (control, value) =>
                        sound.setControl(channel, control, value),
              onPitchBend: ready == null
                  ? null
                  : (amount) => sound.setPitchBend(channel, amount),
            ),
            SoundPresetsComponent(
              presets: presets.store.value,
              name: presets.store.name,
              onApply: (preset) => sound.applyPreset(channel, preset),
              onStartNaming: presets.startNaming,
              onSave: () => presets.save(sound.controls(channel)),
              onDelete: presets.delete,
            ),
          ],
        );
      },
    );
  }
}

// A card per instrument of the song, in its color (music_synth's
// SynthTrackCardWidget): its note count, whether playback and accompaniment
// sound it, its sound (the same menu as yours), its volume, and its other
// controls and presets in a dialog.
class _Instruments extends StatelessWidget {
  const _Instruments({required this.controller, required this.instruments});

  final PracticeController controller;
  final List<ScoreInstrumentEntity> instruments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sound = controller.soundController;
    final playAlong = controller.playAlongController;
    final colors = context.instrumentColors;
    final texts = SynthMixerTextsEntity(
      instrumentSounds: l10n.instruments,
      soundFont: l10n.soundfonts,
      soundFontTooltip: '',
      simpleSynth: SoundEntity.synthPiano.label(context),
      simpleSynthTooltip: '',
      off: l10n.off,
      synth: l10n.on,
      synthTooltip: l10n.the_song_plays_this_instrument,
      original: '',
      originalTooltip: '',
      instrument: l10n.instrument,
      hideOnSheet: '',
      showOnSheet: '',
      xNotes: l10n.x_notes,
    );
    return ListenableBuilder(
      listenable: Listenable.merge([sound.store, playAlong.store]),
      builder: (context, child) {
        final song = playAlong.store.state;
        final state = sound.store.state;
        if (song is! PlayAlongStoreReadyState ||
            state is! SoundStoreReadyState) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final (i, instrument) in instruments.indexed)
              if (state.channels[SynthChannelEntity.part(instrument.part)]
                  case final channelState?)
                _card(
                  context,
                  texts: texts,
                  name: instrument.name.isEmpty
                      ? l10n.instrument_x(i + 1)
                      : instrument.name,
                  color: colors.of(i),
                  notes: song.song.noteCount(instrument.part),
                  channel: SynthChannelEntity.part(instrument.part),
                  channelState: channelState,
                ),
          ],
        );
      },
    );
  }

  Widget _card(
    BuildContext context, {
    required SynthMixerTextsEntity texts,
    required String name,
    required Color color,
    required int notes,
    required SynthChannelEntity channel,
    required SoundChannelState channelState,
  }) {
    final sound = controller.soundController;
    return SynthTrackCardWidget(
      track: MixTrackEntity(
        id: channel.id,
        name: name,
        // Marks it as one the synth plays; the notes themselves are the
        // song's.
        notes: Float64List(0),
        source: channelState.muted
            ? TrackSourceEnum.off
            : TrackSourceEnum.synth,
        volume: channelState.controls[SoundControlEnum.volume]!,
        loading: channelState.loadingSound != null,
      ),
      name: name,
      color: color,
      notes: notes,
      // Its sound is picked with the app's menu (instrumentPicker).
      instruments: const [],
      texts: texts,
      onSource: (source) =>
          sound.setMuted(channel, muted: source == TrackSourceEnum.off),
      onVolume: (volume) =>
          sound.setControl(channel, SoundControlEnum.volume, volume),
      onInstrument: (_) {},
      instrumentPicker: _SoundMenu(controller: controller, channel: channel),
      action: _SoundControlsButton(
        controller: controller,
        channel: channel,
        title: name,
      ),
    );
  }
}

// With a song open, the player's sound can follow the instrument they play;
// with the microphone on, their notes don't sound at all.
class _MatchInstrument extends StatelessWidget {
  const _MatchInstrument({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sound = controller.soundController.store;
    final mic = controller.microphoneInputController.store;
    final playAlong = controller.playAlongController.store;
    return ListenableBuilder(
      listenable: Listenable.merge([sound, mic, playAlong]),
      builder: (context, child) {
        final song = playAlong.state;
        final matched = sound.matched?.part;
        final name = switch (song) {
          PlayAlongStoreReadyState(song: final open) when matched != null =>
            open.partName(matched),
          _ => null,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mic.listening)
              Text(
                l10n.the_notes_the_microphone_hears_do_not_sound,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            // With a song, your sound follows the instrument you play, or
            // is your own; without one it is always your own.
            if (song is PlayAlongStoreReadyState) ...[
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.link),
                    label: Text(l10n.selected_instrument),
                    tooltip: l10n.match_the_instrument_you_play,
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.tune),
                    label: Text(l10n.custom),
                  ),
                ],
                selected: {sound.matching},
                onSelectionChanged: (s) =>
                    controller.setMatchInstrument(s.first),
              ),
              if (sound.matching && name != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.sounds_as_x(name)),
                ),
            ],
            if (!sound.matching || song is! PlayAlongStoreReadyState) ...[
              const SizedBox(height: 12),
              _SoundMenu(
                controller: controller,
                channel: SynthChannelEntity.input,
              ),
              _SoundControlsButton(
                controller: controller,
                channel: SynthChannelEntity.input,
                title: l10n.sound,
              ),
            ],
          ],
        );
      },
    );
  }
}

// How the song plays back: what it is, its speed and each instrument's
// sound. Only with a song open.
class _PlaybackPanel extends StatelessWidget {
  const _PlaybackPanel({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final playAlong = controller.playAlongController;
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.viewStore,
        playAlong.store,
        playAlong.viewStore,
      ]),
      builder: (context, child) {
        final state = playAlong.store.state;
        if (state is! PlayAlongStoreReadyState) {
          return const SizedBox.shrink();
        }
        final song = state.song;
        return PracticeSidePanelComponent(
          open: controller.viewStore.playbackPanelOpen,
          left: true,
          title: l10n.playback,
          closeTooltip: l10n.close_the_playback_panel,
          onClose: controller.togglePlaybackPanel,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(song.title, style: context.textTheme.titleMedium),
                  PlayAlongSongDetailsComponent(song: song),
                  PlayAlongSpeedComponent(
                    song: song,
                    speed: playAlong.viewStore.state.speed,
                    onSpeed: controller.setPlayAlongSpeed,
                  ),
                ],
              ),
            ),
            if (song.instruments.isNotEmpty) ...[
              const Divider(),
              PracticeSettingsSectionComponent(
                icon: Icons.queue_music,
                title: l10n.instruments,
                children: [
                  Text(
                    l10n.how_each_instrument_sounds_in_playback_and_accompaniment,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  _Instruments(
                    controller: controller,
                    instruments: song.instruments,
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

// With a song open: the instruments you play, ticked in their colors, the
// hands when one has two staves, and how the song helps (accompaniment,
// restarting on mistakes, fingering).
class _YourParts extends StatelessWidget {
  const _YourParts({required this.controller});

  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final playAlong = controller.playAlongController;
    final sound = controller.soundController;
    final colors = context.instrumentColors;
    return ListenableBuilder(
      listenable: Listenable.merge([
        playAlong.store,
        playAlong.viewStore,
        sound.store,
      ]),
      builder: (context, child) {
        final state = playAlong.store.state;
        if (state is! PlayAlongStoreReadyState) {
          return const SizedBox.shrink();
        }
        final song = state.song;
        final view = playAlong.viewStore.state;
        final sounds = switch (sound.store.state) {
          SoundStoreReadyState(:final channels) => channels,
          _ => const <SynthChannelEntity, SoundChannelState>{},
        };
        final instruments = song.instruments;
        // The hands are one choice for all your two-staff instruments: they
        // show under the first, saying so when there are more.
        final twoHanded = [
          for (final i in instruments)
            if (state.parts.contains(i.part) && song.isTwoHanded(i.part))
              i.part,
        ];
        final hands = PlayAlongHandsComponent(
          hands: view.hands,
          onHands: playAlong.setHands,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (instruments.isNotEmpty) ...[
              const Divider(),
              PracticeSettingsSectionComponent(
                icon: Icons.queue_music,
                title: l10n.your_parts,
                children: [
                  Text(
                    l10n.tick_the_ones_you_play_the_song_waits_for_their_notes,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  PracticeInstrumentListComponent(
                    instruments: [
                      for (final (i, instrument) in instruments.indexed)
                        (
                          name: instrument.name.isEmpty
                              ? l10n.instrument_x(i + 1)
                              : instrument.name,
                          sound:
                              sounds[SynthChannelEntity.part(
                                    instrument.part,
                                  )]
                                  ?.current
                                  .label(context),
                          color: colors.of(i),
                          yours: state.parts.contains(instrument.part),
                          below: twoHanded.firstOrNull == instrument.part
                              ? twoHanded.length > 1
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        spacing: 6,
                                        children: [
                                          Text(
                                            l10n.hands_for_every_instrument_with_two_staves,
                                            style: context.textTheme.bodySmall,
                                          ),
                                          hands,
                                        ],
                                      )
                                    : hands
                              : null,
                        ),
                    ],
                    onToggle: (i) => controller.togglePart(instruments[i].part),
                  ),
                ],
              ),
            ],
            const Divider(),
            PracticeSettingsSectionComponent(
              icon: Icons.school_outlined,
              title: l10n.options,
              children: [
                PlayAlongPracticeComponent(
                  song: song,
                  parts: state.parts,
                  view: view,
                  onAccompaniment: playAlong.setAccompaniment,
                  onRestartOnMistakes: playAlong.setRestartOnMistakes,
                  onMode: playAlong.setPracticeMode,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
