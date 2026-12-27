import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the external browser/app; logs and ignores bad URLs.
Future<void> openExternalUrl(String url) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) {
    AppLogger().error('[openExternalUrl] unparseable URL: $url');
    return;
  }
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e, st) {
    AppLogger().error('[openExternalUrl] launchUrl failed', e, st);
  }
}
