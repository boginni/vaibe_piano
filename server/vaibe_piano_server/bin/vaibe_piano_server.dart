import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:vaibe_piano_server/vaibe_piano_server.dart';

Future<void> main() async {
  final settings = ServerSettingsEntity.fromEnvironment(Platform.environment);
  final serviceAccountJson = settings.storesUsageInMemory
      ? ''
      : await File(settings.serviceAccountPath).readAsString();
  final handler = await ServerDependencies(
    settings,
    log: stderr.writeln,
  ).handler(serviceAccountJson: serviceAccountJson);
  final pipeline = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(handler);
  final server = await shelf_io.serve(
    pipeline,
    InternetAddress.anyIPv4,
    settings.port,
  );

  stdout.writeln('Listening on port ${server.port}');
}
