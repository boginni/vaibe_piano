import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/failures/open_with_failure.dart';
import '../../domain/repositories/open_with_repository.dart';
import '../datasources/open_with_datasource.dart';
import '../stores/open_with_watch_store.dart';

class OpenWithRepositoryImpl implements OpenWithRepository {
  const OpenWithRepositoryImpl(this.datasource, {required this.store});

  final OpenWithDatasource datasource;
  final OpenWithWatchStore store;

  /// A file manager may send several: a song is opened one at a time, so the
  /// first.
  @override
  Future<Result<String?>> launchFile() async {
    try {
      return Result.success((await datasource.launchFiles()).firstOrNull);
    } catch (e, s) {
      return Result.failure(OpenWithFailure(e, s));
    }
  }

  @override
  void watch({
    required void Function(String path) onFile,
    required void Function(Failure failure) onFailure,
  }) {
    stopWatching();
    store.subscription = datasource.openedFiles().listen(
      onFile,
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
