import 'song_hand_enum.dart';

class SongNoteEntity {
  const SongNoteEntity({
    required this.startQuarters,
    required this.lengthQuarters,
    required this.pitch,
    required this.hand,
  });

  factory SongNoteEntity.fromJson(Map<String, dynamic> json) => SongNoteEntity(
    startQuarters: (json['start'] as num).toDouble(),
    lengthQuarters: (json['length'] as num).toDouble(),
    pitch: json['pitch'] as int,
    hand: SongHandEnum.values.byName(json['hand'] as String),
  );

  static const lowestPitch = 21;
  static const highestPitch = 108;

  final double startQuarters;
  final double lengthQuarters;
  final int pitch;
  final SongHandEnum hand;

  bool get isPlayable {
    final isOnPiano = pitch >= lowestPitch && pitch <= highestPitch;
    final hasPlace = startQuarters >= 0 && lengthQuarters > 0;

    return isOnPiano && hasPlace;
  }

  Map<String, dynamic> toJson() => {
    'start': startQuarters,
    'length': lengthQuarters,
    'pitch': pitch,
    'hand': hand.name,
  };
}
