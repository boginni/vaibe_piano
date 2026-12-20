import 'package:music_synth/music_synth.dart';

class SoundFontPresetsModel {
  const SoundFontPresetsModel(this.presets);

  /// MEASURED: in FluidR3, GeneralUser GS and TimGM6mb, half of bank 0 match.
  ///
  /// MEASURED: in Jeux, an organ font numbered 0 to 127, one of 128.
  static const double _generalMidiShare = 0.25;

  final List<SynthInstrumentEntity> presets;

  bool get isGeneralMidi {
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
