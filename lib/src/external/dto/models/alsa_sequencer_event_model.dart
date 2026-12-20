/// QUIRK: packed as WinMM's short messages: status low, then two data bytes.
class AlsaSequencerEventModel {
  const AlsaSequencerEventModel({
    required this.type,
    required this.channel,
    this.note = 0,
    this.velocity = 0,
    this.parameter = 0,
    this.value = 0,
  });

  /// QUIRK: a `snd_seq_event_type_t`.
  final int type;
  final int channel;
  final int note;
  final int velocity;

  final int parameter;

  /// The [AlsaSequencerEventModel]'s value; a pitch bend runs from -8192 to 8191.
  final int value;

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

  /// QUIRK: `SND_SEQ_EVENT_PORT_START` or `PORT_EXIT`; clients come before their ports.
  bool get isDeviceChange => type == 63 || type == 64;

  int _pitchBend(int status) {
    final bend = (value + 8192).clamp(0, 16383);

    return 0xE0 | status | (bend & 0x7F) << 8 | (bend >> 7) << 16;
  }
}
