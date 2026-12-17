import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/shell/opened_file_entity.dart';
import '../../../domain/dto/entities/shell/opened_file_kind_enum.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/repositories/open_with_repository.dart';
import 'shell_song_controller.dart';
import 'shell_sound_font_controller.dart';

/// A song file the system gives the app opens in place of the song open,
/// which is let go of as when another is picked; a SoundFont is shown, to be
/// added.
class ShellOpenWithController {
  const ShellOpenWithController(
    this.repository, {
    required this.songController,
    required this.soundFontController,
  });

  final OpenWithRepository repository;
  final ShellSongController songController;
  final ShellSoundFontController soundFontController;

  Future<Result<OpenedFileEntity?>> launchFile() => repository.launchFile();

  Future<void> open(OpenedFileEntity file) => switch (file.kind) {
    OpenedFileKindEnum.song => songController.openRecentSong(file.path),
    OpenedFileKindEnum.soundFont => soundFontController.preview(
      SoundFontEntity(file.path),
    ),
  };

  void watch() {
    repository.watch(
      onFile: (file) => unawaited(open(file)),
      onFailure: (failure) => failure.throwError(),
    );
  }

  void stopWatching() => repository.stopWatching();

  Future<void> registerWithSystem() async {
    final result = await repository.registerWithSystem();

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
