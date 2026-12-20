import 'dart:async';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/shell/free_play_view_enum.dart';
import '../../metronome/controllers/metronome_controller.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../blank_sheet/controllers/blank_sheet_controller.dart';
import 'keys_held_store.dart';
import 'shell_layout_controller.dart';
import 'shell_performance_controller.dart';
import 'shell_store.dart';

class ShellFreePlayController {
  const ShellFreePlayController({
    required this.store,
    required this.keysHeldStore,
    required this.layoutController,
    required this.performanceController,
    required this.blankSheetController,
    required this.metronomeController,
    required this.playAlongController,
  });

  final ShellStore store;
  final KeysHeldStore keysHeldStore;
  final ShellLayoutController layoutController;
  final ShellPerformanceController performanceController;
  final BlankSheetController blankSheetController;
  final MetronomeController metronomeController;
  final PlayAlongController playAlongController;

  bool get isShown =>
      store.view.freePlayView.showsSheet &&
      playAlongController.store.state is PlayAlongStoreInitialState;

  void keepTempo() {
    final settings = metronomeController.store.settings;

    blankSheetController.setTempo(
      bpm: settings.bpm,
      beatsPerBar: settings.beatsPerBar,
    );
  }

  void open() {
    final settings = metronomeController.store.settings;

    blankSheetController
      ..setOptions(
        shouldWriteNotes: store.view.blankSheetNotes,
        shouldDrawDots: store.view.blankSheetDots,
      )
      ..open(
        store.view.instrumentView,
        bpm: settings.bpm,
        beatsPerBar: settings.beatsPerBar,
      );
  }

  void clear() => open();

  void heard(List<HeardPitchEntity> pitches) {
    playAlongController.traceController.heard(pitches);

    if (isShown) {
      blankSheetController.heard(pitches);
    }
  }

  void advance(Duration elapsed) {
    blankSheetController.advance(elapsed);

    if (keysHeldStore.notes.isNotEmpty) {
      blankSheetController.sounding(performanceController.keysSounding());
    }
  }

  Future<void> setFreePlayView(FreePlayViewEnum view) async {
    performanceController.releaseAll();
    await layoutController.setView(store.view.copyWith(freePlayView: view));
    open();
  }

  Future<void> setInstrumentView(InstrumentViewEnum instrumentView) async {
    await layoutController.setView(
      store.view.copyWith(instrumentView: instrumentView),
    );
    performanceController.releaseAll();
    open();
  }

  Future<void> setBlankSheetNotes(bool isOn) async {
    await layoutController.setView(store.view.copyWith(blankSheetNotes: isOn));
    blankSheetController.setOptions(
      shouldWriteNotes: isOn,
      shouldDrawDots: store.view.blankSheetDots,
    );
  }

  Future<void> setBlankSheetDots(bool isOn) async {
    await layoutController.setView(store.view.copyWith(blankSheetDots: isOn));
    blankSheetController.setOptions(
      shouldWriteNotes: store.view.blankSheetNotes,
      shouldDrawDots: isOn,
    );
  }
}
