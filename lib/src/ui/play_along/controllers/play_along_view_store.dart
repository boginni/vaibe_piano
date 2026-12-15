import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';

class PlayAlongViewStore extends ChangeNotifier
    implements ValueListenable<PlayAlongViewStoreState> {
  PlayAlongViewStoreState _state = const PlayAlongViewStoreState.initial();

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
    this.hiddenParts = const {},
    this.hideMuted = true,
    this.mutedParts = const {},
    this.fingeringExplanation = true,
    this.letterNames = const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
    this.solfegeNames = const ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
  });

  const PlayAlongViewStoreState.initial() : this();

  static const baseStaffSpace = 10.0;

  static const zooms = [0.6, 0.75, 0.9, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0];
  static const defaultZoomIndex = 3;

  static const speeds = [0.25, 0.4, 0.5, 0.6, 0.75, 0.9, 1.0, 1.25];

  final bool noteNames;
  final NoteNamingEnum naming;
  final int zoomIndex;

  final double speed;

  final PlayAlongHandsEnum hands;

  final bool accompaniment;

  final bool restartOnMistakes;

  final PracticeModeEnum mode;

  final bool fingering;

  final bool horizontal;

  final bool follow;

  final bool trace;

  final Set<PlayAlongHandsEnum> hiddenHands;

  /// The song's instruments the player chose not to see; they still play.
  final Set<String> hiddenParts;

  /// Whether the instruments switched off in playback are left off the song
  /// view too.
  final bool hideMuted;

  /// The instruments switched off in playback, as the sound has them.
  final Set<String> mutedParts;

  final bool fingeringExplanation;

  final List<String> letterNames;
  final List<String> solfegeNames;

  double get zoom => zooms[zoomIndex];

  Set<String> get hiddenOnSheet => {
    ...hiddenParts,
    if (hideMuted) ...mutedParts,
  };

  static int zoomIndexOf(double zoom) {
    var bestIndex = defaultZoomIndex;

    for (var i = 0; i < zooms.length; i++) {
      if ((zooms[i] - zoom).abs() < (zooms[bestIndex] - zoom).abs()) {
        bestIndex = i;
      }
    }

    return bestIndex;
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
    Set<String>? hiddenParts,
    bool? hideMuted,
    Set<String>? mutedParts,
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
      hiddenParts: hiddenParts ?? this.hiddenParts,
      hideMuted: hideMuted ?? this.hideMuted,
      mutedParts: mutedParts ?? this.mutedParts,
      fingeringExplanation: fingeringExplanation ?? this.fingeringExplanation,
      letterNames: letterNames ?? this.letterNames,
      solfegeNames: solfegeNames ?? this.solfegeNames,
    );
  }
}
