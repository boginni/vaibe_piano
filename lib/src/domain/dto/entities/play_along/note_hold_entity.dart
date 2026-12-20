import 'let_go_enum.dart';

final class NoteHoldEntity {
  const NoteHoldEntity({this.heldShare = 1, this.letGo = LetGoEnum.inTime});

  final double heldShare;

  final LetGoEnum letGo;
}
