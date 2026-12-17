import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:side_outputs/side_outputs.dart';

import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../stores/soloud_routes_store.dart';

/// A mixing bus that can be heard on another device than the engine's.
class RoutedBus {
  RoutedBus._(
    this._side,
    this._bus,
    this._tap, {
    required this.engineVolume,
  });

  final SideOutputs _side;
  final Bus _bus;
  final int _tap;
  final double engineVolume;
  bool _filtered = false;

  /// The bus's own volume and the engine's come after its filters, so after
  /// the tap.
  void setVolume(double volume) => _side.setGain(_tap, volume * engineVolume);

  /// A custom filter is the only way to a bus's samples, experimental since
  /// SoLoud 5.3.
  void _sendTo(int? output) {
    if (_filtered == false && output != null) {
      _filtered = true;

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

/// SoLoud plays on one device. What must be heard elsewhere has its buses
/// tapped and played on a device of its own (side_outputs), some 25 ms later.
class SoloudRoutesDatasource {
  const SoloudRoutesDatasource(
    this._side, {
    required this.engineVolume,
    required this.store,
  });

  final SideOutputs _side;
  final double engineVolume;
  final SoloudRoutesStore store;

  /// Null once every tap is taken: the bus then stays on the engine's device.
  RoutedBus? add(Bus bus, AudioOutputTargetEnum target) {
    if (store.usedTaps == SideOutputs.taps) {
      return null;
    }

    final routed = RoutedBus._(
      _side,
      bus,
      store.usedTaps++,
      engineVolume: engineVolume,
    )..setVolume(1);

    (store.buses[target] ??= []).add(routed);

    if (store.devices.containsKey(target)) {
      routed._sendTo(target.index);
    }

    return routed;
  }

  /// To a device by its name, or with null back to the engine's.
  Future<void> send(AudioOutputTargetEnum target, String? device) async {
    final isAlreadySent =
        store.devices[target] == device &&
        (device == null || _side.alive(target.index));

    if (isAlreadySent) {
      return;
    }

    _sendBuses(target, null);

    if (store.devices.remove(target) != null) {
      await _side.close(target.index);
    }

    if (device != null) {
      await _side.open(target.index, device);
      store.devices[target] = device;
      _sendBuses(target, target.index);
    }
  }

  void _sendBuses(AudioOutputTargetEnum target, int? output) {
    for (final bus in store.buses[target] ?? const <RoutedBus>[]) {
      bus._sendTo(output);
    }
  }

  void close() {
    for (final target in store.devices.keys) {
      _sendBuses(target, null);

      unawaited(_side.close(target.index));
    }

    store.devices.clear();
    store.buses.clear();
    store.usedTaps = 0;
  }
}
