import 'dart:async';

import 'package:flutter/services.dart';
import 'package:platform_io/platform_io.dart';

/// The runner's side of "Open with" (linux/runner/my_application.cc,
/// windows/runner/flutter_window.cpp, macos/Runner/OpenWithInput.swift). It
/// keeps the files the app was started with, and holds the ones sent while
/// it runs until `watch` says the app listens. Only desktops have one.
class OpenWithDatasource {
  const OpenWithDatasource(
    this.host, {
    this.channel = const MethodChannel('vaibe_piano/open_with'),
  });

  final HostPlatformDatasource host;
  final MethodChannel channel;

  Future<List<String>> launchFiles() async {
    if (!host.platform.isDesktop) {
      return const [];
    }

    return await channel.invokeListMethod<String>('launchFiles') ?? const [];
  }

  Stream<String> openedFiles() {
    if (!host.platform.isDesktop) {
      return const Stream.empty();
    }

    late final StreamController<String> controller;

    Future<void> listen() async {
      channel.setMethodCallHandler((call) async {
        if (call.method == 'openFiles') {
          for (final path in (call.arguments as List).cast<String>()) {
            controller.add(path);
          }
        }
      });

      try {
        await channel.invokeMethod<void>('watch');
      } catch (e, s) {
        controller.addError(e, s);
      }
    }

    controller = StreamController<String>(
      onListen: listen,
      onCancel: () => channel.setMethodCallHandler(null),
    );

    return controller.stream;
  }
}
