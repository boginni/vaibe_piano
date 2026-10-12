import '../entities/metronome_sound.dart';
import '../entities/percussion.dart';
import '../repositories/percussion_repository.dart';

/// Sounds one step of the metronome pattern: the first beat of the bar is
/// accented, and the drum kit plays a groove instead of a single voice.
class PlayMetronomeStep {
  const PlayMetronomeStep(this._percussion);

  static const double _accent = 1.0;
  static const double _normal = 0.6;

  final PercussionRepository _percussion;

  /// [step] counts from the start of the bar, in units of
  /// [MetronomeSound.stepsPerBeat] per beat.
  void call({
    required MetronomeSound sound,
    required int step,
    required int beatsPerBar,
    double volume = 1,
  }) {
    final beat = step ~/ sound.stepsPerBeat;
    final onBeat = step % sound.stepsPerBeat == 0;
    final downbeat = onBeat && beat == 0;

    void hit(Percussion voice, double level) =>
        _percussion.hit(voice, level * volume);

    switch (sound) {
      case .click:
        downbeat ? hit(.clickAccent, _accent) : hit(.click, _normal);
      case .woodblock:
        downbeat ? hit(.woodblockAccent, _accent) : hit(.woodblock, _normal);
      case .cowbell:
        downbeat ? hit(.cowbellAccent, _accent) : hit(.cowbell, _normal);
      case .hiHat:
        hit(.hiHat, downbeat ? _accent : _normal);
      case .drumKit:
        hit(.hiHat, onBeat ? 0.55 : 0.3);
        if (!onBeat) return;
        // Backbeat on the odd beats; a three-beat bar gets oom-pah-pah.
        final backbeat = beat.isOdd || (beatsPerBar == 3 && beat != 0);
        backbeat ? hit(.snare, 0.8) : hit(.kick, _accent);
    }
  }
}
