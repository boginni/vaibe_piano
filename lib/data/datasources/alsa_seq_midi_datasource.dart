import 'dart:async';
import 'dart:convert';
import 'dart:io';

typedef SeqMidiPort = ({String address, String name});

/// Reads MIDI through the ALSA sequencer using the alsa-utils command line
/// tools, so no native library is needed. Unlike the raw device nodes, which
/// only one reader can hold, sequencer ports can be shared with other apps
/// (a browser using Web MIDI, a DAW...).
class AlsaSeqMidiDataSource {
  static final _clientPattern = RegExp(r"^client (\d+): '(.*)' \[(.*)\]$");
  static final _portPattern = RegExp(r"^\s+(\d+) '(.*)'$");

  // Keeps the tools' output in the format the parsers expect.
  static const _environment = {'LC_ALL': 'C'};

  Future<List<SeqMidiPort>> listPorts() async {
    final ProcessResult result;
    try {
      result = await Process.run('aconnect', ['-i'], environment: _environment);
    } on ProcessException {
      return [];
    }
    if (result.exitCode != 0) return [];
    return parsePorts(result.stdout as String);
  }

  /// Hardware input ports in the output of `aconnect -i`.
  static List<SeqMidiPort> parsePorts(String listing) {
    final ports = <SeqMidiPort>[];
    String? client;
    String? clientName;
    for (final line in const LineSplitter().convert(listing)) {
      final clientMatch = _clientPattern.firstMatch(line);
      if (clientMatch != null) {
        // Only sound cards: skips the system timer, MIDI Through and the
        // ports other applications expose.
        final isHardware = clientMatch.group(3)!.contains('card=');
        client = isHardware ? clientMatch.group(1) : null;
        clientName = clientMatch.group(2);
        continue;
      }
      final portMatch = _portPattern.firstMatch(line);
      if (portMatch == null || client == null) continue;
      final port = int.parse(portMatch.group(1)!);
      ports.add((
        address: '$client:$port',
        name: port == 0 ? clientName! : '$clientName (port ${port + 1})',
      ));
    }
    return ports;
  }

  /// Lines `aseqdump` prints for the port at [address], one per MIDI message.
  /// Errors if the port cannot be opened.
  Stream<String> open(String address) {
    Process? process;
    late final StreamController<String> controller;

    Future<void> start() async {
      try {
        final started = process = await Process.start('aseqdump', [
          '-p',
          address,
        ], environment: _environment);
        final stderr = started.stderr.transform(systemEncoding.decoder).join();
        started.stdout
            .transform(systemEncoding.decoder)
            .transform(const LineSplitter())
            .listen(controller.add);
        final exitCode = await started.exitCode;
        if (controller.isClosed) return;
        final message = (await stderr).trim();
        if (exitCode != 0 && message.isNotEmpty) {
          controller.addError(
            ProcessException('aseqdump', ['-p', address], message, exitCode),
          );
        }
        await controller.close();
      } on ProcessException catch (e) {
        controller.addError(e);
        await controller.close();
      }
    }

    controller = StreamController<String>(
      onListen: start,
      onCancel: () => process?.kill(),
    );
    return controller.stream;
  }
}
