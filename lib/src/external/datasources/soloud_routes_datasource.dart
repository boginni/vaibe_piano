import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:side_outputs/side_outputs.dart';

import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import 'soloud_engine_datasource.dart';

// A mixing bus that can be heard on another device than the engine's.
class RoutedBus {
  RoutedBus._(this._side, this._bus, this._tap);

  final SideOutputs _side;
  final Bus _bus;
  final int _tap;
  bool _filtered = false;

  // The bus's own volume and the engine's come after its filters, so after
  // the tap.
  void setVolume(double volume) =>
      _side.setGain(_tap, volume * SoloudEngineDatasource.globalVolume);

  void _send(int? output) {
    if (!_filtered && output != null) {
      _filtered = true;
      // The only way to a bus's samples; experimental since SoLoud 5.3.
      // ignore: experimental_member_use
      _bus.filters.customFilter(0)
        ..activate()
        // ignore: experimental_member_use
        ..setNativeCallback(
          callbackAddress: _side.filterAddress,
          userdataAddress: _side.tapAddress(_tap),
        );
    }
    if (_filtered) {
      _side.route(_tap, output);
    }
  }
}

// SoLoud plays on one device. What must be heard elsewhere has its buses
// tapped and played on a device of its own (side_outputs), some 25 ms later.
class SoloudRoutesDatasource {
  SoloudRoutesDatasource(this._side);

  final SideOutputs _side;

  final Map<AudioOutputTargetEnum, List<RoutedBus>> _buses = {};
  final Map<AudioOutputTargetEnum, String> _devices = {};
  int _taps = 0;

  // Null once every tap is taken: the bus then stays on the engine's device.
  RoutedBus? add(Bus bus, AudioOutputTargetEnum target) {
    if (_taps == SideOutputs.taps) {
      return null;
    }
    final routed = RoutedBus._(_side, bus, _taps++)..setVolume(1);
    (_buses[target] ??= []).add(routed);
    if (_devices.containsKey(target)) {
      routed._send(target.index);
    }
    return routed;
  }

  // To a device by its name, or with null back to the engine's.
  Future<void> send(AudioOutputTargetEnum target, String? device) async {
    if (_devices[target] == device &&
        (device == null || _side.alive(target.index))) {
      return;
    }
    _sendBuses(target, null);
    if (_devices.remove(target) != null) {
      await _side.close(target.index);
    }
    if (device != null) {
      await _side.open(target.index, device);
      _devices[target] = device;
      _sendBuses(target, target.index);
    }
  }

  void _sendBuses(AudioOutputTargetEnum target, int? output) {
    for (final bus in _buses[target] ?? const <RoutedBus>[]) {
      bus._send(output);
    }
  }

  void close() {
    for (final target in _devices.keys) {
      _sendBuses(target, null);
      unawaited(_side.close(target.index));
    }
    _devices.clear();
    _buses.clear();
    _taps = 0;
  }
}
