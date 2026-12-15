import 'const.dart';

class AppAssetsRecommendations {
  const AppAssetsRecommendations._();

  static const _prefix = 'packages/$packageName/assets/recommendations';

  /// Also served from the repository, where it can change without a release.
  static const soundFonts = '$_prefix/soundfonts.json';
}
