import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_kind_enum.dart';
import 'package:vaibe_piano/src/external/dto/models/opened_file_model.dart';

void main() {
  OpenedFileKindEnum kindOf(String path) =>
      OpenedFileModel(path, soundFontExtensions: const {'sf2'}).entity.kind;

  test('given files given to the app '
      'when their kind is told '
      'then a SoundFont is told by its extension, whatever its case, '
      'and anything else is a song', () {
    expect(kindOf('/downloads/FluidR3.sf2'), OpenedFileKindEnum.soundFont);
    expect(kindOf(r'C:\Fonts\JEUX14.SF2'), OpenedFileKindEnum.soundFont);
    expect(kindOf('/scores/minuet.mxl'), OpenedFileKindEnum.song);
    expect(kindOf('/scores/sheet.json'), OpenedFileKindEnum.song);
    expect(kindOf('/scores/no_extension'), OpenedFileKindEnum.song);
  });
}
