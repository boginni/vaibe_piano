import 'package:app_assets/app_assets.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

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
