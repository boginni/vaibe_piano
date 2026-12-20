import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/shell/opened_file_entity.dart';
import '../../../domain/dto/entities/shell/opened_file_kind_enum.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/repositories/open_with_repository.dart';
import 'shell_song_controller.dart';
import 'shell_store.dart';
import 'shell_sound_font_controller.dart';

class ShellOpenWithController {
  const ShellOpenWithController(
    this.repository, {
    required this.store,
    required this.songController,
    required this.soundFontController,
  });

  final OpenWithRepository repository;
  final ShellStore store;
  final ShellSongController songController;
  final ShellSoundFontController soundFontController;

  Future<Result<OpenedFileEntity?>> launchFile() => repository.launchFile();

  Future<void> open(OpenedFileEntity file) => switch (file.kind) {
    OpenedFileKindEnum.song => songController.openRecentSong(file.path),
    OpenedFileKindEnum.soundFont => soundFontController.preview(
      SoundFontEntity(file.path),
    ),
  };

  Future<void> watch() async {
    await stopWatching();
    store.openedFiles = repository.watch().listen(_openSentFile);
  }

  void _openSentFile(Result<OpenedFileEntity> fileResult) {
    if (fileResult.isFailure) {
      fileResult.failure.throwError();
    }

    unawaited(open(fileResult.success));
  }

  Future<void> stopWatching() async {
    await store.openedFiles?.cancel();
    store.openedFiles = null;
  }

  Future<void> registerWithSystem() async {
    final result = await repository.registerWithSystem();

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
