import 'package:url_launcher/url_launcher.dart';

class BrowserDatasource {
  const BrowserDatasource();

  Future<void> open(String url) async {
    final wasOpened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );

    if (wasOpened == false) {
      throw StateError('No browser opened $url');
    }
  }
}
