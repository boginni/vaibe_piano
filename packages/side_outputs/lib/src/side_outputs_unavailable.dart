import 'side_output_exception.dart';

// Where there is no FFI, as on the web: no side device opens, and every tap
// stays in the engine's own mix.
class SideOutputs {
  const SideOutputs();

  static const outputs = 4;
  static const taps = 64;

  int get filterAddress => 0;

  int tapAddress(int tap) => 0;

  // Always throws a SideOutputException, with -1 as its code.
  Future<void> open(
    int output,
    String? name, {
    int sampleRate = 44100,
    int period = 512,
    bool offline = false,
  }) async => throw SideOutputException(name, -1);

  Future<void> close(int output) async {}

  bool alive(int output) => false;

  void route(int tap, int? output) {}

  void setGain(int tap, double gain) {}
}
