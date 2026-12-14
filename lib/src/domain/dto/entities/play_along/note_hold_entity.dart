import 'let_go_enum.dart';

/// How a note played was held, once it is over.
final class NoteHoldEntity {
  const NoteHoldEntity({this.heldShare = 1, this.letGo = LetGoEnum.inTime});

  /// How much of the length it needs it was held for, from 0 to 1.
  final double heldShare;

  final LetGoEnum letGo;
}
