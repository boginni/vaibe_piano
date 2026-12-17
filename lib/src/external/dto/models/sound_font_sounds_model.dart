import 'package:music_synth/music_synth.dart';

import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_family_enum.dart';
import 'sound_font_presets_model.dart';

/// A SoundFont's presets as the sounds the player picks from, by sound id.
final class SoundFontSoundsModel {
  const SoundFontSoundsModel({
    required this.presets,
    required this.isGeneralMidi,
  });

  const SoundFontSoundsModel.none() : presets = const {}, isGeneralMidi = false;

  factory SoundFontSoundsModel.fromInstruments(
    List<SynthInstrumentEntity> instruments,
  ) {
    final isGeneralMidi = SoundFontPresetsModel(instruments).isGeneralMidi;

    final sortedIndexes = [for (var i = 0; i < instruments.length; i++) i]
      ..sort((index, otherIndex) {
        final preset = instruments[index];

        final otherPreset = instruments[otherIndex];
        final isOrderedByBank =
            isGeneralMidi == false && preset.bank != otherPreset.bank;

        return preset.percussion != otherPreset.percussion
            ? (preset.percussion ? 1 : -1)
            : isOrderedByBank
            ? preset.bank.compareTo(otherPreset.bank)
            : preset.program != otherPreset.program
            ? preset.program.compareTo(otherPreset.program)
            : preset.bank.compareTo(otherPreset.bank);
      });

    return SoundFontSoundsModel(
      presets: {for (final i in sortedIndexes) 'sf2:$i': instruments[i]},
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

  /// A drum part sounds on the first drum kit, the standard one in a
  /// General MIDI SoundFont, whatever the font's numbering.
  SoundEntity? findSoundOf(ScoreInstrumentEntity instrument) {
    if (instrument.percussion) {
      final kit = presets.entries
          .where((entry) => entry.value.percussion)
          .firstOrNull;

      return kit == null
          ? null
          : SoundEntity(
              id: kit.key,
              name: kit.value.name,
              family: SoundFamilyEnum.drumKits,
            );
    }

    final program =
        instrument.program ??
        GeneralMidiInstrumentEnum.ofName(instrument.name)?.program;

    if (program == null || isGeneralMidi == false) {
      return null;
    }

    MapEntry<String, SynthInstrumentEntity>? bestEntry;

    for (final entry in presets.entries) {
      final preset = entry.value;

      if (preset.percussion || preset.program != program) {
        continue;
      }

      if (bestEntry == null || preset.bank < bestEntry.value.bank) {
        bestEntry = entry;
      }
    }

    return bestEntry == null
        ? null
        : SoundEntity(
            id: bestEntry.key,
            name: bestEntry.value.name,
            family: SoundFamilyEnum.ofProgram(program),
          );
  }
}
