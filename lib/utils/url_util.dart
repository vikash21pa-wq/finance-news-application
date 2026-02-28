import 'package:url_launcher/url_launcher.dart';

Future<void> openUrl(String urlString) async {
  final uri = Uri.tryParse(urlString);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Silently ignore if the URL can't be opened
  }
}
