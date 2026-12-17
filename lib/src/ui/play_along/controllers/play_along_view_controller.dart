import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/song_entity.dart';
import '../../../domain/dto/entities/play_along/song_place_entity.dart';
import 'play_along_store.dart';
import 'play_along_view_store.dart';

class PlayAlongViewController {
  const PlayAlongViewController({
    required this.store,
    required this.viewStore,
    required this.scoreView,
  });

  final PlayAlongStore store;
  final PlayAlongViewStore viewStore;
  final ScoreViewController scoreView;

  void setNoteNames(bool on) => update((s) => s.copyWith(noteNames: on));

  void setFingering(bool on) => update((s) => s.copyWith(fingering: on));

  void showHands(Set<PlayAlongHandsEnum> shownHands) {
    if (shownHands.isEmpty) {
      return;
    }

    update(
      (s) => s.copyWith(
        hiddenHands: {PlayAlongHandsEnum.right, PlayAlongHandsEnum.left}
            .difference(
              shownHands,
            ),
      ),
    );
  }

  /// Shows or hides one of the song's instruments in the song view; it
  /// still plays.
  void showPart(String part, {required bool shown}) => update(
    (s) => s.copyWith(
      hiddenParts: shown
          ? ({...s.hiddenParts}..remove(part))
          : {...s.hiddenParts, part},
    ),
  );

  void setHideMuted(bool on) => update((s) => s.copyWith(hideMuted: on));

  /// Follows the instruments switched off in playback.
  void setMutedParts(Set<String> parts) {
    final view = viewStore.state;

    final isSameMuted =
        parts.length == view.mutedParts.length &&
        parts.containsAll(view.mutedParts);

    if (isSameMuted) {
      return;
    }

    update((s) => s.copyWith(mutedParts: parts));
  }

  void setHorizontal(bool on) => update((s) => s.copyWith(horizontal: on));

  void setFollow(bool on) => update((s) => s.copyWith(follow: on));

  void setFingeringExplanation(bool on) =>
      update((s) => s.copyWith(fingeringExplanation: on));

  void setNaming(NoteNamingEnum naming) =>
      update((s) => s.copyWith(naming: naming));

  void zoomIn() => update((s) => s.copyWith(zoomIndex: s.zoomIndex + 1));

  void zoomOut() => update((s) => s.copyWith(zoomIndex: s.zoomIndex - 1));

  void resetZoom() => update(
    (s) => s.copyWith(zoomIndex: PlayAlongViewStoreState.defaultZoomIndex),
  );

  void setAccompaniment(bool on) =>
      update((s) => s.copyWith(accompaniment: on));

  void update(
    PlayAlongViewStoreState Function(PlayAlongViewStoreState state) change,
  ) {
    viewStore.state = change(viewStore.state);
    final state = store.state;

    scoreView.setOptions(
      _scoreOptions(
        viewStore.state,
        state is PlayAlongStoreSuccessState ? state.song.score : null,
      ),
    );
  }

  static ScoreViewOptionsEntity _scoreOptions(
    PlayAlongViewStoreState view,
    ScoreEntity? score,
  ) => ScoreViewOptionsEntity(
    noteNames: view.shownNoteNames,
    fingering: view.fingering,
    staffSpace: view.staffSpace,
    horizontal: view.horizontal,
    follow: view.follow,
    hiddenParts: view.hiddenOnSheet,
    hiddenStaves: score == null
        ? const {}
        : _hiddenStaves(score, view.hiddenHands),
  );

  static Set<int> _hiddenStaves(
    ScoreEntity score,
    Set<PlayAlongHandsEnum> hands,
  ) {
    if (hands.isEmpty) {
      return const {};
    }

    final count = <String, int>{};

    for (final staff in score.staves) {
      count[staff.part] = (count[staff.part] ?? 0) + 1;
    }

    final seen = <String>{};
    final hiddenStaves = <int>{};

    for (var i = 0; i < score.staves.length; i++) {
      final part = score.staves[i].part;
      final isTwoHanded = count[part]! > 1;

      if (isTwoHanded == false) {
        continue;
      }

      final hand = seen.add(part)
          ? PlayAlongHandsEnum.right
          : PlayAlongHandsEnum.left;

      if (hands.contains(hand)) {
        hiddenStaves.add(i);
      }
    }

    return hiddenStaves;
  }

  void showScore(SongEntity song) => scoreView.load(
    song.score,
    song.timing,
    options: _scoreOptions(viewStore.state, song.score),
  );

  void useLevel() => viewStore.state = viewStore.state.copyWith(
    hands: PlayAlongHandsEnum.both,
    speed: 1,
    hiddenHands: const {},
    hiddenParts: const {},
  );

  /// A song opened afresh: its parts share names with the last one's.
  void showAllParts() =>
      viewStore.state = viewStore.state.copyWith(hiddenParts: const {});

  void usePlace(SongPlaceEntity place) =>
      viewStore.state = viewStore.state.copyWith(
        hands: place.hands,
        speed: place.speed,
        noteNames: place.noteNames,
        zoomIndex: PlayAlongViewStoreState.zoomIndexOf(place.zoom),
        horizontal: place.horizontal,
        follow: place.follow,
        trace: place.trace,
        hiddenHands: {
          if (place.rightHandHidden) PlayAlongHandsEnum.right,
          if (place.leftHandHidden) PlayAlongHandsEnum.left,
        },
        hiddenParts: place.hiddenParts,
        mode: place.mode,
        accompaniment: place.accompaniment,
        restartOnMistakes: place.restartOnMistakes,
      );
}
