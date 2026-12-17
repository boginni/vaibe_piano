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

        if (preset.percussion != otherPreset.percussion) {
          return preset.percussion ? 1 : -1;
        }

        final isOrderedByBank =
            isGeneralMidi == false && preset.bank != otherPreset.bank;

        if (isOrderedByBank) {
          return preset.bank.compareTo(otherPreset.bank);
        }

        if (preset.program != otherPreset.program) {
          return preset.program.compareTo(otherPreset.program);
        }

        return preset.bank.compareTo(otherPreset.bank);
      });

    return SoundFontSoundsModel(
      presets: {for (final i in sortedIndexes) 'sf2:$i': instruments[i]},
      isGeneralMidi: isGeneralMidi,
    );
  }

  final Map<String, SynthInstrumentEntity> presets;
  final bool isGeneralMidi;

  List<SoundEntity> get sounds => [
    for (final numberedPreset in presets.entries)
      SoundEntity(
        id: numberedPreset.key,
        name: numberedPreset.value.name,
        family: _familyOf(numberedPreset.value),
        bank: isGeneralMidi || numberedPreset.value.percussion
            ? null
            : numberedPreset.value.bank,
      ),

    SoundEntity.synthPiano,
  ];

  SoundFamilyEnum _familyOf(SynthInstrumentEntity preset) {
    if (preset.percussion) {
      return SoundFamilyEnum.drumKits;
    }

    return isGeneralMidi
        ? SoundFamilyEnum.ofProgram(preset.program)
        : SoundFamilyEnum.bank;
  }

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

    for (final presetEntry in presets.entries) {
      final preset = presetEntry.value;

      if (preset.percussion || preset.program != program) {
        continue;
      }

      if (bestEntry == null || preset.bank < bestEntry.value.bank) {
        bestEntry = presetEntry;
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
