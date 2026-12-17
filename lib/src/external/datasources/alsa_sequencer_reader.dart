import 'dart:async';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

import '../dto/models/alsa_sequencer_bindings_model.dart';
import 'alsa_sequencer_datasource.dart';

/// Reads the sequencer in an isolate of its own, waiting on it as a poll,
/// and sends each MIDI message on as a short message (an `int`), or, from the
/// announce port, `true` for each device come or gone. It sends its own port
/// first, to be told to stop; an error stops it, sent on.
class AlsaSequencerReader {
  const AlsaSequencerReader({required this.sources, this.announce = false});

  /// Each a `client:port`.
  final List<String> sources;

  /// Whether it reads the announce port's device changes, not messages.
  final bool announce;

  /// How long a wait lasts before it looks whether to stop, in ms. Input
  /// ends the wait at once.
  int get stopCheckMs => 100;

  Future<void> read(SendPort messagePort) async {
    final stop = ReceivePort();
    final stopped = Completer<void>();

    stop.listen((_) {
      if (stopped.isCompleted == false) {
        stopped.complete();
      }
    });

    messagePort.send(stop.sendPort);

    final alsa = AlsaSequencerDatasource(
      alsaSequencerBindings(),
    );

    try {
      final sequencer = alsa.openForInput();

      try {
        alsa.listenTo(sequencer, sources);

        final descriptors = alsa.pollDescriptors(sequencer);

        while (!stopped.isCompleted) {
          if (alsa.waitForInput(sequencer, descriptors, stopCheckMs)) {
            for (final event in alsa.readWaiting(sequencer)) {
              if (announce) {
                if (event.isDeviceChange) {
                  messagePort.send(true);
                }
              } else if (event.shortMessage case final message?) {
                messagePort.send(message);
              }
            }
          }

          await Future<void>.delayed(Duration.zero);
        }

        calloc.free(descriptors);
      } finally {
        alsa.close(sequencer);
      }
    } catch (e) {
      messagePort.send(e is Exception ? e : Exception('$e'));
    } finally {
      stop.close();
    }
  }
}
