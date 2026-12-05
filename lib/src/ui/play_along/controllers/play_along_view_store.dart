import 'package:flutter/foundation.dart';

enum NoteNaming { letters, solfege }

// How the sheet is shown, kept from one song to the next.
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
    this.naming = NoteNaming.letters,
    this.zoomIndex = defaultZoomIndex,
    this.letterNames = const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
    this.solfegeNames = const ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
  });

  // Pixels between staff lines at 100%: big enough for crisp heads and
  // symbols on a 1x screen.
  static const baseStaffSpace = 10.0;

  static const zooms = [0.6, 0.75, 0.9, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0];
  static const defaultZoomIndex = 3;

  final bool noteNames;
  final NoteNaming naming;
  final int zoomIndex;

  // The seven note names, C to B, in the app's language.
  final List<String> letterNames;
  final List<String> solfegeNames;

  double get zoom => zooms[zoomIndex];

  double get staffSpace => baseStaffSpace * zoom;

  bool get canZoomIn => zoomIndex < zooms.length - 1;

  bool get canZoomOut => zoomIndex > 0;

  List<String>? get shownNoteNames => noteNames
      ? switch (naming) {
          NoteNaming.letters => letterNames,
          NoteNaming.solfege => solfegeNames,
        }
      : null;

  PlayAlongViewStoreState copyWith({
    bool? noteNames,
    NoteNaming? naming,
    int? zoomIndex,
    List<String>? letterNames,
    List<String>? solfegeNames,
  }) {
    return PlayAlongViewStoreState(
      noteNames: noteNames ?? this.noteNames,
      naming: naming ?? this.naming,
      zoomIndex: (zoomIndex ?? this.zoomIndex).clamp(0, zooms.length - 1),
      letterNames: letterNames ?? this.letterNames,
      solfegeNames: solfegeNames ?? this.solfegeNames,
    );
  }
}
