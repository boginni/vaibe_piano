import 'opened_file_kind_enum.dart';

final class OpenedFileEntity {
  const OpenedFileEntity({required this.path, required this.kind});

  final String path;
  final OpenedFileKindEnum kind;

  @override
  bool operator ==(Object other) =>
      other is OpenedFileEntity && other.path == path && other.kind == kind;

  @override
  int get hashCode => Object.hash(path, kind);
}
