import '../entities/percussion.dart';

abstract interface class PercussionRepository {
  /// Strikes [voice] once. Does nothing until the instrument is loaded.
  void hit(Percussion voice, double volume);
}
