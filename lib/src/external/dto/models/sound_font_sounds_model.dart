import 'package:music_synth/music_synth.dart';

import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_family_enum.dart';
import 'sound_font_presets_model.dart';

// A SoundFont's presets as the sounds the player picks from, by sound id.
final class SoundFontSoundsModel {
  const SoundFontSoundsModel({
    required this.presets,
    required this.isGeneralMidi,
  });

  const SoundFontSoundsModel.none() : presets = const {}, isGeneralMidi = false;

  factory SoundFontSoundsModel.fromInstruments(
    List<SynthInstrumentEntity> instruments,
  ) {
    final isGeneralMidi = SoundFontPresetsModel.isGeneralMidi(instruments);
    final sorted = [...instruments.indexed]
      ..sort((x, y) {
        final (a, b) = (x.$2, y.$2);
        return a.percussion != b.percussion
            ? (a.percussion ? 1 : -1)
            : !isGeneralMidi && a.bank != b.bank
            ? a.bank.compareTo(b.bank)
            : a.program != b.program
            ? a.program.compareTo(b.program)
            : a.bank.compareTo(b.bank);
      });
    return SoundFontSoundsModel(
      presets: {for (final (i, preset) in sorted) 'sf2:$i': preset},
      isGeneralMidi: isGeneralMidi,
    );
  }

  final Map<String, SynthInstrumentEntity> presets;
  final bool isGeneralMidi;

  List<SoundEntity> get sounds => [
    for (final MapEntry(key: id, value: preset) in presets.entries)
      SoundEntity(
        id: id,
        name: preset.name,
        family: preset.percussion
            ? SoundFamilyEnum.drumKits
            : isGeneralMidi
            ? SoundFamilyEnum.ofProgram(preset.program)
            : SoundFamilyEnum.bank,
        bank: isGeneralMidi || preset.percussion ? null : preset.bank,
      ),
    SoundEntity.synthPiano,
  ];

  SoundEntity? findSoundOf(ScoreInstrumentEntity instrument) {
    final program =
        instrument.program ??
        GeneralMidiInstrumentEnum.ofName(instrument.name)?.program;
    if (program == null || !isGeneralMidi) {
      return null;
    }
    MapEntry<String, SynthInstrumentEntity>? best;
    for (final entry in presets.entries) {
      final preset = entry.value;
      if (preset.percussion || preset.program != program) {
        continue;
      }
      if (best == null || preset.bank < best.value.bank) {
        best = entry;
      }
    }
    return best == null
        ? null
        : SoundEntity(
            id: best.key,
            name: best.value.name,
            family: SoundFamilyEnum.ofProgram(program),
          );
  }
}
