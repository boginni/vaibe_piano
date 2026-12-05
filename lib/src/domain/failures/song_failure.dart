import 'package:error_handler_with_result/error_handler_with_result.dart';

class SongPickFailure extends Failure {
  const SongPickFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SongPickFailure: $error';
}

class SongLoadFailure extends Failure {
  const SongLoadFailure(this.path, this.error, super.stackTrace);

  final String path;
  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SongLoadFailure: $path: $error';
}

class RecentSongsFailure extends Failure {
  const RecentSongsFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'RecentSongsFailure: $error';
}

class SelectionExportFailure extends Failure {
  const SelectionExportFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SelectionExportFailure: $error';
}
