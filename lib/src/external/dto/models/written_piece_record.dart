import 'note_value_record.dart';

final class WrittenPieceRecord {
  const WrittenPieceRecord({
    required this.start,
    required this.value,
  });

  final double start;
  final NoteValueRecord value;
}
