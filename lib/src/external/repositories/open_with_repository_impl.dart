import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/shell/opened_file_entity.dart';
import '../../domain/failures/open_with_failure.dart';
import '../../domain/repositories/open_with_repository.dart';
import '../datasources/open_with_datasource.dart';
import '../dto/models/opened_file_model.dart';
import '../stores/open_with_watch_store.dart';

class OpenWithRepositoryImpl implements OpenWithRepository {
  const OpenWithRepositoryImpl(
    this.datasource, {
    required this.store,
    this.soundFontExtensions = const {'sf2'},
  });

  final OpenWithDatasource datasource;
  final OpenWithWatchStore store;
  final Set<String> soundFontExtensions;

  /// A file manager may send several: a song is opened one at a time, so the
  /// first.
  @override
  Future<Result<OpenedFileEntity?>> launchFile() async {
    try {
      final path = (await datasource.launchFiles()).firstOrNull;

      return Result.success(
        path == null
            ? null
            : OpenedFileModel(
                path,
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
    store.subscription = datasource.openedFiles().listen(
      (path) => onFile(
        OpenedFileModel(path, soundFontExtensions: soundFontExtensions).entity,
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
}
