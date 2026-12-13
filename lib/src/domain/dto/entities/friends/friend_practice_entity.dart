import 'player_entity.dart';

/// A friend's latest practice, as much of it as friends are shown.
class FriendPracticeEntity {
  const FriendPracticeEntity({
    required this.player,
    required this.songTitle,
    required this.practised,
    required this.at,
  });

  final PlayerEntity player;
  final String songTitle;
  final Duration practised;
  final DateTime at;
}
