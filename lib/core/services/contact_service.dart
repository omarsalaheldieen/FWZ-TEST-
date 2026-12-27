import 'package:url_launcher/url_launcher.dart';

/// Contact actions shared by Contact Us and Help Center.
class ContactService {
  static const String supportEmail = 'info@fwz.gg';
  static const String supportPhone = '+201034112642';

  // Social links
  static const String facebookUrl = 'https://www.facebook.com/fwzesports';
  static const String instagramUrl = 'https://www.instagram.com/fwz_esports/';
  static const String tiktokUrl = 'https://www.tiktok.com/@fwz_esports';
  static const String discordUrl = 'https://discord.gg/tj5ggArCgV';

  Future<void> sendEmail() async {
    final Uri uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      queryParameters: {'subject': 'Support'},
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch email client');
    }
  }

  Future<void> makePhoneCall() async {
    final Uri uri = Uri(scheme: 'tel', path: supportPhone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> openLiveChat() async {
    // WhatsApp
    final Uri whatsapp = Uri.parse('https://wa.me/201034112642');

    if (await canLaunchUrl(whatsapp)) {
      await launchUrl(whatsapp, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> openDiscord() async {
    final Uri uri = Uri.parse(discordUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Opens an external URL directly (canLaunchUrl gives false negatives for
  /// https on Android).
  Future<void> openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No handler available — silently ignore.
    }
  }
}
