import 'dart:async';

import '../../../domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import '../../../domain/dto/entities/play_along/fingering_paste_entity.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/sheet_selection_entity.dart';
import '../../../domain/dto/entities/play_along/song_entity.dart';
import '../../../domain/repositories/fingering_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_store.dart';
import 'play_along_view_store.dart';
import 'play_along_run_controller.dart';
import 'play_along_view_controller.dart';

class PlayAlongFingeringController {
  const PlayAlongFingeringController(
    this.fingeringRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.viewController,
    required this.runController,
  });

  final FingeringRepository fingeringRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final PlayAlongViewController viewController;
  final PlayAlongRunController runController;

  Future<void> askFingering(FingeringRequestModeEnum mode) async {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final hands = viewStore.state.hands;
    final result = await fingeringRepository.request(
      state.path,
      state.song,
      SheetSelectionEntity(
        from: state.from,
        until: state.until,
        parts: state.parts,
      ),
      isRightHand: hands != PlayAlongHandsEnum.left,
      isLeftHand: hands != PlayAlongHandsEnum.right,
      mode: mode,
      shouldExplain: viewStore.state.fingeringExplanation,
    );

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> copyFingeringRetry() async {
    final result = await fingeringRepository.retry();

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<FingeringPasteEntity?> pasteFingering() async {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return null;
    }

    final result = await fingeringRepository.paste(state.path, state.song);

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showSong(result.success.song);

    return result.success;
  }

  Future<void> clearFingering() async {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final result = await fingeringRepository.clear(state.path, state.song);

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showSong(result.success);
  }

  void _showSong(SongEntity song) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    viewController.showScore(song);

    store.state = state.copyWith(song: song);

    if (state.listening == false) {
      runController.startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }
}
