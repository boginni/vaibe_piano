import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/repositories/open_with_repository.dart';
import 'shell_song_controller.dart';

/// A song file the system gives the app opens in place of the song open,
/// which is let go of as when another is picked.
class ShellOpenWithController {
  const ShellOpenWithController(
    this.repository, {
    required this.songController,
  });

  final OpenWithRepository repository;
  final ShellSongController songController;

  Future<Result<String?>> launchFile() => repository.launchFile();

  Future<void> open(String path) => songController.openRecentSong(path);

  void watch() {
    repository.watch(
      onFile: (path) => unawaited(open(path)),
      onFailure: (failure) => failure.throwError(),
    );
  }

  void stopWatching() => repository.stopWatching();
}
