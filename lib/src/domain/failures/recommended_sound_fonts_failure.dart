import 'package:error_handler_with_result/error_handler_with_result.dart';

class RecommendedSoundFontsFailure extends Failure {
  const RecommendedSoundFontsFailure(
    this.error,
    super.stackTrace, {
    this.isOffline = false,
  });

  final Object error;

  /// The repository couldn't be reached: no internet, most likely.
  final bool isOffline;

  @override
  bool get isFatal => false;

  @override
  String toString() =>
      'RecommendedSoundFontsFailure: $error${isOffline ? ' (offline)' : ''}';
}
