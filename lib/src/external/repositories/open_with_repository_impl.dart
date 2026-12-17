import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_open_with/feature_open_with.dart';

import '../../domain/dto/entities/shell/opened_file_entity.dart';
import '../../domain/failures/open_with_failure.dart';
import '../../domain/repositories/open_with_repository.dart';
import '../dto/models/opened_file_model.dart';
import '../stores/open_with_watch_store.dart';

/// Folders are never declared for the app, so none is opened.
class OpenWithRepositoryImpl implements OpenWithRepository {
  const OpenWithRepositoryImpl(
    this.receiver,
    this.registration, {
    required this.store,
    required this.registersWithSystem,
    this.soundFontExtensions = const {'sf2'},
  });

  final OpenWithReceiver receiver;
  final OpenWithRegistration registration;
  final OpenWithWatchStore store;

  /// Only a release build: a debug one would take the files from the app
  /// installed.
  final bool registersWithSystem;
  final Set<String> soundFontExtensions;

  /// A file manager may send several: a song is opened one at a time, so the
  /// first.
  @override
  Future<Result<OpenedFileEntity?>> launchFile() async {
    try {
      final openedFile = (await receiver.launchPaths())
          .where((path) => !path.isFolder)
          .firstOrNull;

      return Result.success(
        openedFile == null
            ? null
            : OpenedFileModel(
                openedFile.path,
                soundFontExtensions: soundFontExtensions,
              ).entity,
      );
    } catch (e, s) {
      return Result.failure(OpenWithFailure(e, s));
    }
  }

  @override
  void watch({
    required void Function(OpenedFileEntity file) onFile,
    required void Function(Failure failure) onFailure,
  }) {
    stopWatching();
    store.subscription = receiver
        .openedPaths()
        .where((openedPath) => !openedPath.isFolder)
        .listen(
          (openedPath) => onFile(
            OpenedFileModel(
              openedPath.path,
              soundFontExtensions: soundFontExtensions,
            ).entity,
          ),
          onError: (Object error, StackTrace stackTrace) =>
              onFailure(OpenWithFailure(error, stackTrace)),
        );
  }

  @override
  void stopWatching() {
    unawaited(store.subscription?.cancel());
    store.subscription = null;
  }

  @override
  Future<Result<void>> registerWithSystem() async {
    if (registersWithSystem == false) {
      return const Result.success(null);
    }

    try {
      await registration.register();

      return const Result.success(null);
    } catch (e, s) {
      return Result.failure(OpenWithFailure(e, s));
    }
  }
}
