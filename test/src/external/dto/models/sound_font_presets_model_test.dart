import 'package:flutter_test/flutter_test.dart';
import 'package:music_synth/music_synth.dart';
import 'package:vaibe_piano/src/external/dto/models/sound_font_presets_model.dart';

SynthInstrumentEntity _preset(int program, String name, {int bank = 0}) =>
    SynthInstrumentEntity(
      program: program,
      name: name,
      bank: bank,
      percussion: bank >= 128,
    );

void main() {
  test('given presets named as their General MIDI numbers say '
      'when checked '
      'then the SoundFont is General MIDI', () {
    expect(
      SoundFontPresetsModel.isGeneralMidi([
        _preset(0, 'Yamaha Grand Piano'),
        _preset(19, 'Church Organ'),
        _preset(40, 'Violin'),
        _preset(81, 'Saw Wave'),
      ]),
      isTrue,
    );
  });

  test('given an organ SoundFont numbered from 0 '
      'when checked '
      'then it is not General MIDI', () {
    expect(
      SoundFontPresetsModel.isGeneralMidi([
        _preset(0, 'Montre 8'),
        _preset(1, 'Prestant 4'),
        _preset(2, 'Doublette 2'),
        _preset(19, 'Gamba 8'),
        _preset(25, 'Trompette 8'),
      ]),
      isFalse,
    );
  });

  test('given only drum kits '
      'when checked '
      'then it is not General MIDI', () {
    expect(
      SoundFontPresetsModel.isGeneralMidi([
        _preset(0, 'Standard', bank: 128),
      ]),
      isFalse,
    );
  });
}
