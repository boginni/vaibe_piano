/// An event read from the ALSA sequencer (`snd_seq_event_t`), as the MIDI
/// message it stands for, packed as WinMM's short messages are: the status
/// in the low byte, then the two data bytes.
class AlsaSequencerEventModel {
  const AlsaSequencerEventModel({
    required this.type,
    required this.channel,
    this.note = 0,
    this.velocity = 0,
    this.parameter = 0,
    this.value = 0,
  });

  /// `snd_seq_event_type_t`.
  final int type;
  final int channel;
  final int note;
  final int velocity;

  /// A controller's number.
  final int parameter;

  /// A controller's value, a program, or the pitch bend from -8192 to 8191.
  final int value;

  /// Null for an event that is no MIDI message the app reads.
  int? get shortMessage {
    final status = channel & 0x0F;

    return switch (type) {
      6 => 0x90 | status | (note & 0x7F) << 8 | (velocity & 0x7F) << 16,
      7 => 0x80 | status | (note & 0x7F) << 8 | (velocity & 0x7F) << 16,
      10 => 0xB0 | status | (parameter & 0x7F) << 8 | (value & 0x7F) << 16,
      11 => 0xC0 | status | (value & 0x7F) << 8,
      13 => _pitchBend(status),
      _ => null,
    };
  }

  /// A port came or went (`SND_SEQ_EVENT_PORT_START`, `PORT_EXIT`), on the
  /// announce port. Not clients: a client comes before its ports.
  bool get isDeviceChange => type == 63 || type == 64;

  int _pitchBend(int status) {
    final bend = (value + 8192).clamp(0, 16383);

    return 0xE0 | status | (bend & 0x7F) << 8 | (bend >> 7) << 16;
  }
}
