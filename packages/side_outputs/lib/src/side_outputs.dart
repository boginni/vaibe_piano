import 'dart:ffi';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

import 'side_outputs_bindings.dart';

class SideOutputException implements Exception {
  const SideOutputException(this.name, this.code);

  final String? name;

  // miniaudio's error, or 1 when no device has that name.
  final int code;

  @override
  String toString() => 'SideOutputException: ${name ?? 'default'}: $code';
}

// Output devices besides the one an audio engine plays on, and the taps that
// send them part of its mix. A tap is a filter callback: put it last on a
// mixing bus, and while it is routed to an output the bus is heard there and
// not in the engine's own mix.
class SideOutputs {
  const SideOutputs();

  static const outputs = 4;
  static const taps = 64;

  int get filterAddress =>
      Native.addressOf<NativeFunction<TapFilter>>(sideTapFilter).address;

  int tapAddress(int tap) => sideTapData(tap).address;

  // Opening a device takes a while, so it never holds up the caller's
  // isolate. Throws a SideOutputException.
  Future<void> open(
    int output,
    String? name, {
    int sampleRate = 44100,
    int period = 512,
    bool offline = false,
  }) async {
    final code = await Isolate.run(
      () => _open(output, name, sampleRate, period, offline),
    );
    if (code != 0) {
      throw SideOutputException(name, code);
    }
  }

  static int _open(
    int output,
    String? name,
    int sampleRate,
    int period,
    bool offline,
  ) => using(
    (arena) => sideOutputOpen(
      output,
      name == null ? nullptr : name.toNativeUtf8(allocator: arena),
      sampleRate,
      period,
      offline ? 1 : 0,
    ),
  );

  Future<void> close(int output) => Isolate.run(() => sideOutputClose(output));

  bool alive(int output) => sideOutputAlive(output) == 1;

  // To an output, or with null back to where the sound came from.
  void route(int tap, int? output) => sideTapRoute(tap, output ?? -1);

  void setGain(int tap, double gain) => sideTapGain(tap, gain);
}
