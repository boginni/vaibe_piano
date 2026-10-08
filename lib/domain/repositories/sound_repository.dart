abstract interface class SoundRepository {
  /// Loads the instrument. Must complete before any note is played.
  Future<void> initialize();

  void noteOn(int note, double velocity);

  void noteOff(int note);

  Future<void> dispose();
}
