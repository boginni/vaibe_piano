import '../../../domain/dto/entities/shell/opened_file_entity.dart';
import '../../../domain/dto/entities/shell/opened_file_kind_enum.dart';

/// What a file is, by its extension: a SoundFont's, else a song's.
final class OpenedFileModel {
  const OpenedFileModel(this.path, {required this.soundFontExtensions});

  final String path;
  final Set<String> soundFontExtensions;

  OpenedFileEntity get entity => OpenedFileEntity(
    path: path,
    kind: soundFontExtensions.contains(path.split('.').last.toLowerCase())
        ? OpenedFileKindEnum.soundFont
        : OpenedFileKindEnum.song,
  );
}
