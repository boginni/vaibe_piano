import 'song_note_entity.dart';
import 'token_usage_entity.dart';

class VariationAnswerEntity {
  const VariationAnswerEntity({required this.notes, required this.usage});

  factory VariationAnswerEntity.fromJson(Map<String, dynamic> json) =>
      VariationAnswerEntity(
        notes: [
          for (final noteJson in json['notes'] as List)
            SongNoteEntity.fromJson(noteJson as Map<String, dynamic>),
        ],
        usage: TokenUsageEntity.fromJson(
          json['usage'] as Map<String, dynamic>,
        ),
      );

  final List<SongNoteEntity> notes;
  final TokenUsageEntity usage;

  Map<String, dynamic> toJson() => {
    'notes': [for (final note in notes) note.toJson()],
    'usage': usage.toJson(),
  };
}
