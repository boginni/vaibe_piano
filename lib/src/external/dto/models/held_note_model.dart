import 'dart:math' as math;

import '../../../domain/dto/entities/play_along/let_go_enum.dart';
import '../../../domain/dto/entities/play_along/note_hold_entity.dart';

final class HeldNoteModel {
  const HeldNoteModel({required this.start, required this.end});

  final double start;
  final double end;

  /// How far from its end letting go is in time: freeGap, or half of a shorter
  /// note, or the window, the margin a press has, when wider.
  double endMargin({required double window, required double freeGap}) =>
      math.max(window, math.min((end - start) / 2, freeGap));

  /// How it was held when let go then; at infinity, when the run is over or
  /// paused, it is no fault.
  NoteHoldEntity letGoAt(
    double quarters, {
    required double window,
    required double freeGap,
  }) {
    final margin = endMargin(window: window, freeGap: freeGap);
    final neededLength = end - start - margin;
    final heldLength = quarters - start;

    final isLetGoEarly = neededLength > 0 && heldLength < neededLength - 1e-6;

    if (isLetGoEarly) {
      return NoteHoldEntity(
        heldShare: math.max(0, heldLength / neededLength),
        letGo: LetGoEnum.early,
      );
    }

    final isLetGoLate = quarters.isFinite && quarters > end + margin + 1e-6;

    return isLetGoLate
        ? const NoteHoldEntity(letGo: LetGoEnum.late)
        : const NoteHoldEntity();
  }
}
