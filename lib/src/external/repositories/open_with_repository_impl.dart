import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_open_with/feature_open_with.dart';

import '../../domain/dto/entities/shell/opened_file_entity.dart';
import '../../domain/failures/open_with_failure.dart';
import '../../domain/repositories/open_with_repository.dart';
import '../dto/models/opened_file_model.dart';

class OpenWithRepositoryImpl implements OpenWithRepository {
  const OpenWithRepositoryImpl(
    this.receiver,
    this.registration, {
    required this.registersWithSystem,
    this.soundFontExtensions = const {'sf2'},
  });

  final OpenWithReceiver receiver;
  final OpenWithRegistration registration;

  /// QUIRK: a debug build would take the files from the installed app.
  final bool registersWithSystem;
  final Set<String> soundFontExtensions;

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
  Stream<Result<OpenedFileEntity>> watch() {
    return receiver
        .openedPaths()
        .where((openedPath) => openedPath.isFolder == false)
        .map(
          (openedPath) => OpenedFileModel(
            openedPath.path,
            soundFontExtensions: soundFontExtensions,
          ).entity,
        )
        .handleError(
          (Object error, StackTrace stackTrace) =>
              throw OpenWithFailure(error, stackTrace),
        )
        .toResultStream();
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
