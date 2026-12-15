import 'dart:ffi';

import 'package:ffi/ffi.dart';

/// The ALSA sequencer's functions in `libasound`, and `poll` from the C
/// library, looked up once.
class AlsaSequencerBindingsModel {
  const AlsaSequencerBindingsModel({
    required this.open,
    required this.close,
    required this.setClientName,
    required this.clientId,
    required this.createSimplePort,
    required this.connectFrom,
    required this.eventInput,
    required this.pollCount,
    required this.pollDescriptors,
    required this.poll,
    required this.clientInfoMalloc,
    required this.clientInfoFree,
    required this.clientInfoSetClient,
    required this.queryNextClient,
    required this.clientInfoClient,
    required this.clientInfoCard,
    required this.clientInfoName,
    required this.portInfoMalloc,
    required this.portInfoFree,
    required this.portInfoSetClient,
    required this.portInfoSetPort,
    required this.queryNextPort,
    required this.portInfoPort,
    required this.portInfoCapability,
    required this.portInfoName,
  });

  final int Function(Pointer<Pointer<Void>>, Pointer<Utf8>, int, int) open;
  final int Function(Pointer<Void>) close;
  final int Function(Pointer<Void>, Pointer<Utf8>) setClientName;
  final int Function(Pointer<Void>) clientId;
  final int Function(Pointer<Void>, Pointer<Utf8>, int, int) createSimplePort;
  final int Function(Pointer<Void>, int, int, int) connectFrom;
  final int Function(Pointer<Void>, Pointer<Pointer<Uint8>>) eventInput;
  final int Function(Pointer<Void>, int) pollCount;
  final int Function(Pointer<Void>, Pointer<Uint8>, int, int) pollDescriptors;
  final int Function(Pointer<Uint8>, int, int) poll;
  final int Function(Pointer<Pointer<Void>>) clientInfoMalloc;
  final void Function(Pointer<Void>) clientInfoFree;
  final void Function(Pointer<Void>, int) clientInfoSetClient;
  final int Function(Pointer<Void>, Pointer<Void>) queryNextClient;
  final int Function(Pointer<Void>) clientInfoClient;
  final int Function(Pointer<Void>) clientInfoCard;
  final Pointer<Utf8> Function(Pointer<Void>) clientInfoName;
  final int Function(Pointer<Pointer<Void>>) portInfoMalloc;
  final void Function(Pointer<Void>) portInfoFree;
  final void Function(Pointer<Void>, int) portInfoSetClient;
  final void Function(Pointer<Void>, int) portInfoSetPort;
  final int Function(Pointer<Void>, Pointer<Void>) queryNextPort;
  final int Function(Pointer<Void>) portInfoPort;
  final int Function(Pointer<Void>) portInfoCapability;
  final Pointer<Utf8> Function(Pointer<Void>) portInfoName;
}

/// The functions of this computer's `libasound`. Throws an `ArgumentError` where `libasound` is missing.
AlsaSequencerBindingsModel alsaSequencerBindings() {
  final asound = DynamicLibrary.open('libasound.so.2');
  final libc = DynamicLibrary.process();

  return AlsaSequencerBindingsModel(
    open: asound
        .lookupFunction<
          Int32 Function(Pointer<Pointer<Void>>, Pointer<Utf8>, Int32, Int32),
          int Function(Pointer<Pointer<Void>>, Pointer<Utf8>, int, int)
        >('snd_seq_open'),
    close: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>),
          int Function(Pointer<Void>)
        >(
          'snd_seq_close',
        ),
    setClientName: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Pointer<Utf8>),
          int Function(Pointer<Void>, Pointer<Utf8>)
        >('snd_seq_set_client_name'),
    clientId: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>),
          int Function(Pointer<Void>)
        >(
          'snd_seq_client_id',
        ),
    createSimplePort: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Pointer<Utf8>, Uint32, Uint32),
          int Function(Pointer<Void>, Pointer<Utf8>, int, int)
        >('snd_seq_create_simple_port'),
    connectFrom: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Int32, Int32, Int32),
          int Function(Pointer<Void>, int, int, int)
        >('snd_seq_connect_from'),
    eventInput: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Pointer<Pointer<Uint8>>),
          int Function(Pointer<Void>, Pointer<Pointer<Uint8>>)
        >('snd_seq_event_input'),
    pollCount: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Int16),
          int Function(Pointer<Void>, int)
        >('snd_seq_poll_descriptors_count'),
    pollDescriptors: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Pointer<Uint8>, Uint32, Int16),
          int Function(Pointer<Void>, Pointer<Uint8>, int, int)
        >('snd_seq_poll_descriptors'),
    poll: libc
        .lookupFunction<
          Int32 Function(Pointer<Uint8>, UnsignedLong, Int32),
          int Function(Pointer<Uint8>, int, int)
        >('poll'),
    clientInfoMalloc: asound
        .lookupFunction<
          Int32 Function(Pointer<Pointer<Void>>),
          int Function(Pointer<Pointer<Void>>)
        >('snd_seq_client_info_malloc'),
    clientInfoFree: asound
        .lookupFunction<
          Void Function(Pointer<Void>),
          void Function(Pointer<Void>)
        >(
          'snd_seq_client_info_free',
        ),
    clientInfoSetClient: asound
        .lookupFunction<
          Void Function(Pointer<Void>, Int32),
          void Function(Pointer<Void>, int)
        >('snd_seq_client_info_set_client'),
    queryNextClient: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Pointer<Void>),
          int Function(Pointer<Void>, Pointer<Void>)
        >('snd_seq_query_next_client'),
    clientInfoClient: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>),
          int Function(Pointer<Void>)
        >(
          'snd_seq_client_info_get_client',
        ),
    clientInfoCard: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>),
          int Function(Pointer<Void>)
        >(
          'snd_seq_client_info_get_card',
        ),
    clientInfoName: asound
        .lookupFunction<
          Pointer<Utf8> Function(Pointer<Void>),
          Pointer<Utf8> Function(Pointer<Void>)
        >('snd_seq_client_info_get_name'),
    portInfoMalloc: asound
        .lookupFunction<
          Int32 Function(Pointer<Pointer<Void>>),
          int Function(Pointer<Pointer<Void>>)
        >('snd_seq_port_info_malloc'),
    portInfoFree: asound
        .lookupFunction<
          Void Function(Pointer<Void>),
          void Function(Pointer<Void>)
        >(
          'snd_seq_port_info_free',
        ),
    portInfoSetClient: asound
        .lookupFunction<
          Void Function(Pointer<Void>, Int32),
          void Function(Pointer<Void>, int)
        >('snd_seq_port_info_set_client'),
    portInfoSetPort: asound
        .lookupFunction<
          Void Function(Pointer<Void>, Int32),
          void Function(Pointer<Void>, int)
        >('snd_seq_port_info_set_port'),
    queryNextPort: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>, Pointer<Void>),
          int Function(Pointer<Void>, Pointer<Void>)
        >('snd_seq_query_next_port'),
    portInfoPort: asound
        .lookupFunction<
          Int32 Function(Pointer<Void>),
          int Function(Pointer<Void>)
        >(
          'snd_seq_port_info_get_port',
        ),
    portInfoCapability: asound
        .lookupFunction<
          Uint32 Function(Pointer<Void>),
          int Function(Pointer<Void>)
        >('snd_seq_port_info_get_capability'),
    portInfoName: asound
        .lookupFunction<
          Pointer<Utf8> Function(Pointer<Void>),
          Pointer<Utf8> Function(Pointer<Void>)
        >('snd_seq_port_info_get_name'),
  );
}
