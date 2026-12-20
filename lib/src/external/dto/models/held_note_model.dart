import 'dart:math' as math;

import '../../../domain/dto/entities/play_along/let_go_enum.dart';
import '../../../domain/dto/entities/play_along/note_hold_entity.dart';

final class HeldNoteModel {
  const HeldNoteModel({required this.start, required this.end});

  final double start;
  final double end;

  double endMargin({required double window, required double freeGap}) =>
      math.max(window, math.min((end - start) / 2, freeGap));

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
