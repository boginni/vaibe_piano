@DefaultAsset('package:side_outputs/src/side_outputs_bindings.dart')
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';

typedef TapFilter =
    Void Function(
      Pointer<Float> buffer,
      UnsignedInt samples,
      UnsignedInt bufferSize,
      UnsignedInt channels,
      Float sampleRate,
      Double time,
      Pointer<Float> params,
      Uint64 changed,
      UnsignedInt paramCount,
      Pointer<Void> userData,
    );

@Native<Int Function(Int, Pointer<Utf8>, Uint32, Uint32, Int)>(
  symbol: 'side_output_open',
)
external int sideOutputOpen(
  int output,
  Pointer<Utf8> name,
  int sampleRate,
  int period,
  int offline,
);

@Native<Void Function(Int)>(symbol: 'side_output_close')
external void sideOutputClose(int output);

@Native<Int Function(Int)>(symbol: 'side_output_alive')
external int sideOutputAlive(int output);

@Native<Void Function(Int, Int)>(symbol: 'side_tap_route')
external void sideTapRoute(int tap, int output);

@Native<Void Function(Int, Float)>(symbol: 'side_tap_gain')
external void sideTapGain(int tap, double gain);

@Native<Pointer<Void> Function(Int)>(symbol: 'side_tap_data')
external Pointer<Void> sideTapData(int tap);

@Native<TapFilter>(symbol: 'side_tap_filter')
external void sideTapFilter(
  Pointer<Float> buffer,
  int samples,
  int bufferSize,
  int channels,
  double sampleRate,
  double time,
  Pointer<Float> params,
  int changed,
  int paramCount,
  Pointer<Void> userData,
);

@Native<Void Function(Int, Pointer<Float>, Uint32)>(symbol: 'side_output_pull')
external void sideOutputPull(int output, Pointer<Float> out, int frames);
