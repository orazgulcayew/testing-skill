import 'package:url_launcher/url_launcher.dart';

class UrlConstants {
  UrlConstants._();

  static const String downloadUrl = 'https://coinalarm.app/#download';

  static Future<void> launchDownloadUrl() async {
    launchUrl(
      Uri.parse(downloadUrl),
      mode: LaunchMode.externalApplication,
    );
  }
}
