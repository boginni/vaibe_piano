import 'song_note_entity.dart';
import 'variation_direction_enum.dart';

class VariationAskEntity {
  const VariationAskEntity({
    required this.title,
    required this.beatsPerBar,
    required this.sharps,
    required this.direction,
    required this.notes,
  });

  factory VariationAskEntity.fromJson(Map<String, dynamic> json) =>
      VariationAskEntity(
        title: json['title'] as String,
        beatsPerBar: json['beats_per_bar'] as int,
        sharps: json['sharps'] as int,
        direction: VariationDirectionEnum.values.byName(
          json['direction'] as String,
        ),
        notes: [
          for (final noteJson in json['notes'] as List)
            SongNoteEntity.fromJson(noteJson as Map<String, dynamic>),
        ],
      );

  final String title;
  final int beatsPerBar;
  final int sharps;
  final VariationDirectionEnum direction;
  final List<SongNoteEntity> notes;

  Map<String, dynamic> toJson() => {
    'title': title,
    'beats_per_bar': beatsPerBar,
    'sharps': sharps,
    'direction': direction.name,
    'notes': [for (final note in notes) note.toJson()],
  };
}
