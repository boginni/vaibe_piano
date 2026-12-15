import 'package:app_assets/app_assets.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

/// The list in the repository on GitHub, so that editing it there reaches
/// players without a release; a debug build reads the app's own copy, so
/// that an edit can be seen before it is pushed.
class RecommendedSoundFontsDatasource {
  const RecommendedSoundFontsDatasource(
    this.client,
    this.bundle, {
    required this.readsLocalCopy,
    this.url =
        'https://raw.githubusercontent.com/boginni/vaibe_piano/master/'
        'packages/app_assets/assets/recommendations/soundfonts.json',
    this.timeout = const Duration(seconds: 5),
  });

  final http.Client client;
  final AssetBundle bundle;
  final bool readsLocalCopy;
  final String url;
  final Duration timeout;

  /// Throws a `ClientException` or a `TimeoutException` when the repository
  /// can't be reached, a `StateError` when it answers with an error.
  Future<String> read() async {
    if (readsLocalCopy) {
      return bundle.loadString(AppAssetsRecommendations.soundFonts);
    }

    final response = await client.get(Uri.parse(url)).timeout(timeout);

    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode} from $url');
    }

    return response.body;
  }
}
