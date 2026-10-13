import '../entities/piano_control.dart';

abstract interface class SoundRepository {
  /// Loads the instrument. Must complete before any note is played.
  Future<void> initialize();

  void noteOn(int note, double velocity);

  void noteOff(int note);

  /// Sets [control] to [value], from 0.0 to 1.0.
  void setControl(PianoControl control, double value);

  /// Bends the pitch of every note; [amount] runs from -1.0 to 1.0.
  void setPitchBend(double amount);

  Future<void> dispose();
}
