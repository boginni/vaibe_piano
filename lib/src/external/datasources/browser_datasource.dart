import 'package:url_launcher/url_launcher.dart';

class BrowserDatasource {
  const BrowserDatasource();

  Future<void> open(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );

    if (opened == false) {
      throw StateError('No browser opened $url');
    }
  }
}
