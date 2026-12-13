import 'package:music_synth/music_synth.dart';

abstract final class SoundFontPresetsModel {
  /// In the General MIDI fonts tried (FluidR3, GeneralUser GS, TimGM6mb) about
  /// half the names of bank 0 name an instrument of their number's family; in
  /// Jeux, an organ font numbered 0 to 127, one of 128.
  static const double _generalMidiShare = 0.25;

  static bool isGeneralMidi(Iterable<SynthInstrumentEntity> presets) {
    final melodic = presets.where((p) => p.bank == 0 && !p.percussion).toList();

    if (melodic.isEmpty) {
      return false;
    }

    final matching = melodic.where((preset) {
      final program = GeneralMidiInstrumentEnum.ofName(preset.name)?.program;

      return program != null && program ~/ 8 == preset.program ~/ 8;
    });

    return matching.length >= melodic.length * _generalMidiShare;
  }
}
