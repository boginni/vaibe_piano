import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/practice_mode_enum.dart';
import '../../../domain/dto/entities/note_naming_enum.dart';
import '../../../domain/dto/entities/play_along_hands_enum.dart';

// How the sheet is shown and how fast it goes. A song opens with its own
// (its place), or keeps the last song's when it has none.
class PlayAlongViewStore extends ChangeNotifier
    implements ValueListenable<PlayAlongViewStoreState> {
  PlayAlongViewStoreState _state = const PlayAlongViewStoreState();

  PlayAlongViewStoreState get state => _state;

  set state(PlayAlongViewStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  PlayAlongViewStoreState get value => _state;
}

final class PlayAlongViewStoreState {
  const PlayAlongViewStoreState({
    this.noteNames = false,
    this.naming = NoteNamingEnum.letters,
    this.zoomIndex = defaultZoomIndex,
    this.speed = 1,
    this.hands = PlayAlongHandsEnum.both,
    this.accompaniment = false,
    this.restartOnMistakes = false,
    this.mode = PracticeModeEnum.wait,
    this.fingering = true,
    this.horizontal = false,
    this.follow = true,
    this.trace = true,
    this.hiddenHands = const {},
    this.fingeringExplanation = true,
    this.letterNames = const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
    this.solfegeNames = const ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
  });

  // Pixels between staff lines at 100%: big enough for crisp heads and
  // symbols on a 1x screen.
  static const baseStaffSpace = 10.0;

  static const zooms = [0.6, 0.75, 0.9, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0];
  static const defaultZoomIndex = 3;

  static const speeds = [0.25, 0.4, 0.5, 0.6, 0.75, 0.9, 1.0, 1.25];

  final bool noteNames;
  final NoteNamingEnum naming;
  final int zoomIndex;

  // 1 is the written tempo: for listening and for the cursor.
  final double speed;

  // Whether a step waits on both hands, or either one.
  final PlayAlongHandsEnum hands;

  // While you practise, the song plays the instruments you don't, and the
  // other hand when you practise one.
  final bool accompaniment;

  // A wrong note sounds, and letting go of it goes back to the loop's start
  // (the bar's, without a loop).
  final bool restartOnMistakes;

  // Waiting on each note, or running in tempo and telling which came in
  // time.
  final PracticeModeEnum mode;

  // Whether fingering is shown, on the sheet and on the keys.
  final bool fingering;

  // The sheet as one line scrolled sideways, so a loop never breaks across
  // lines.
  final bool horizontal;

  // Whether the sheet scrolls to keep the cursor in sight.
  final bool follow;

  // Whether what you play is drawn on the sheet as you practise.
  final bool trace;

  // The hands whose staves are left off the sheet: PlayAlongHandsEnum.right
  // (a part's top staff) or .left (its others). A one-staff part stays.
  final Set<PlayAlongHandsEnum> hiddenHands;

  // Whether a fingering request asks for hand positions explained first.
  final bool fingeringExplanation;

  // The seven note names, C to B, in the app's language.
  final List<String> letterNames;
  final List<String> solfegeNames;

  double get zoom => zooms[zoomIndex];

  // The zoom closest to `zoom`.
  static int zoomIndexOf(double zoom) {
    var best = defaultZoomIndex;
    for (final (i, z) in zooms.indexed) {
      if ((z - zoom).abs() < (zooms[best] - zoom).abs()) {
        best = i;
      }
    }
    return best;
  }

  double get staffSpace => baseStaffSpace * zoom;

  bool get canZoomIn => zoomIndex < zooms.length - 1;

  bool get canZoomOut => zoomIndex > 0;

  List<String>? get shownNoteNames => noteNames
      ? switch (naming) {
          NoteNamingEnum.letters => letterNames,
          NoteNamingEnum.solfege => solfegeNames,
        }
      : null;

  PlayAlongViewStoreState copyWith({
    bool? noteNames,
    NoteNamingEnum? naming,
    int? zoomIndex,
    double? speed,
    PlayAlongHandsEnum? hands,
    bool? accompaniment,
    bool? restartOnMistakes,
    PracticeModeEnum? mode,
    bool? fingering,
    bool? horizontal,
    bool? follow,
    bool? trace,
    Set<PlayAlongHandsEnum>? hiddenHands,
    bool? fingeringExplanation,
    List<String>? letterNames,
    List<String>? solfegeNames,
  }) {
    return PlayAlongViewStoreState(
      noteNames: noteNames ?? this.noteNames,
      naming: naming ?? this.naming,
      zoomIndex: (zoomIndex ?? this.zoomIndex).clamp(0, zooms.length - 1),
      speed: speed ?? this.speed,
      hands: hands ?? this.hands,
      accompaniment: accompaniment ?? this.accompaniment,
      restartOnMistakes: restartOnMistakes ?? this.restartOnMistakes,
      mode: mode ?? this.mode,
      fingering: fingering ?? this.fingering,
      horizontal: horizontal ?? this.horizontal,
      follow: follow ?? this.follow,
      trace: trace ?? this.trace,
      hiddenHands: hiddenHands ?? this.hiddenHands,
      fingeringExplanation: fingeringExplanation ?? this.fingeringExplanation,
      letterNames: letterNames ?? this.letterNames,
      solfegeNames: solfegeNames ?? this.solfegeNames,
    );
  }
}
