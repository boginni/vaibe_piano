import 'dart:async';
import 'dart:io';

typedef RawMidiPort = ({String path, String name});

/// Reads MIDI straight from the kernel's ALSA raw MIDI device nodes, so no
/// native library is needed.
class AlsaRawMidiDataSource {
  static final _portPattern = RegExp(r'midiC(\d+)D(\d+)$');
  static final _cardPattern = RegExp(r'^\s*(\d+) \[.*?\]: .*? - (.+)$');

  Future<List<RawMidiPort>> listPorts() async {
    final dir = Directory('/dev/snd');
    if (!await dir.exists()) return [];

    final cardNames = await _readCardNames();
    final ports = <RawMidiPort>[];
    await for (final entry in dir.list(followLinks: false)) {
      final match = _portPattern.firstMatch(entry.path);
      if (match == null) continue;
      final card = int.parse(match.group(1)!);
      final port = int.parse(match.group(2)!);
      final cardName = cardNames[card] ?? 'MIDI card $card';
      ports.add((
        path: entry.path,
        name: port == 0 ? cardName : '$cardName (port ${port + 1})',
      ));
    }
    ports.sort((a, b) => a.path.compareTo(b.path));
    return ports;
  }

  /// Bytes arriving on the port at [path]. Closes when the device is
  /// unplugged; errors if it cannot be opened.
  Stream<List<int>> open(String path) {
    Process? process;
    late final StreamController<List<int>> controller;

    // The device node blocks on read, and dart:io cannot interrupt a blocked
    // read, so `cat` does the reading and we kill it to stop.
    Future<void> start() async {
      try {
        final started = process = await Process.start('cat', [path]);
        final stderr = started.stderr.transform(systemEncoding.decoder).join();
        started.stdout.listen(controller.add);
        final exitCode = await started.exitCode;
        if (controller.isClosed) return;
        final message = (await stderr).trim();
        if (exitCode != 0 && message.isNotEmpty) {
          controller.addError(FileSystemException(message, path));
        }
        await controller.close();
      } on ProcessException catch (e) {
        controller.addError(e);
        await controller.close();
      }
    }

    controller = StreamController<List<int>>(
      onListen: start,
      onCancel: () => process?.kill(),
    );
    return controller.stream;
  }

  Future<Map<int, String>> _readCardNames() async {
    final names = <int, String>{};
    try {
      final lines = await File('/proc/asound/cards').readAsLines();
      for (final line in lines) {
        final match = _cardPattern.firstMatch(line);
        if (match != null) {
          names[int.parse(match.group(1)!)] = match.group(2)!.trim();
        }
      }
    } on FileSystemException {
      // Fall back to generic names.
    }
    return names;
  }
}
