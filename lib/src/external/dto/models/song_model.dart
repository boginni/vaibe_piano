import '../../../domain/dto/entities/song_entity.dart';
import 'score_model.dart';
import 'timing_model.dart';

class SongModel extends SongEntity {
  const SongModel({
    required super.title,
    required super.score,
    required super.timing,
  });

  // A sheet.json written by music_transcriber.
  factory SongModel.fromSheetJson(
    Map<String, dynamic> json, {
    required String fallbackTitle,
  }) {
    final title = json['title'] as String?;
    return SongModel(
      title: title == null || title.isEmpty ? fallbackTitle : title,
      score: ScoreModel.fromJson(json['score'] as Map<String, dynamic>),
      timing: TimingModel.fromJson(json['timing'] as Map<String, dynamic>),
    );
  }
}
