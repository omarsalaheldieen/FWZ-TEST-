import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Text in both app languages.
@immutable
class LocalizedText {
  final String en;
  final String ar;

  const LocalizedText(this.en, [String? ar]) : ar = ar ?? en;

  String of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
}

/// An FWZ event brand in the "Our Events" accordion.
@immutable
class EventBrand {
  final LocalizedText name;
  final LocalizedText kicker;
  final LocalizedText description;

  /// Bundled image (declared in pubspec.yaml).
  final String imageAsset;
  final Color accent;
  final Color onAccent;

  const EventBrand({
    required this.name,
    required this.kicker,
    required this.description,
    required this.imageAsset,
    required this.accent,
    required this.onAccent,
  });
}

/// A social profile tile.
@immutable
class SocialLink {
  final String name;
  final String url;

  /// 24×24 SVG path data.
  final String iconPath;
  final Color background;
  final Color foreground;

  const SocialLink({
    required this.name,
    required this.url,
    required this.iconPath,
    required this.background,
    required this.foreground,
  });

  String get svg =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="#000000" d="$iconPath"/></svg>';
}

/// Content with no API: FWZ brands and social profiles.
abstract final class EventsHomeStatic {
  static const brands = <EventBrand>[
    EventBrand(
      name: LocalizedText('Esports Summit', 'قمة الرياضات الإلكترونية'),
      kicker: LocalizedText(
        'Since 2018 · Flagship',
        'منذ 2018 · الفعالية الرئيسية',
      ),
      description: LocalizedText(
        'The first major esports event in the MENA region, uniting gamers, '
            'esports professionals and enthusiasts, and global brands.',
        'أول فعالية كبرى للرياضات الإلكترونية في المنطقة، تجمع اللاعبين '
            'والمحترفين والمتحمسين والعلامات التجارية العالمية.',
      ),
      imageAsset: 'assets/images/home/ess.jpg',
      accent: FwzColors.pink,
      onAccent: Colors.white,
    ),
    EventBrand(
      name: LocalizedText('WarPros'),
      kicker: LocalizedText(
        'Since 2020 · Esports league',
        'منذ 2020 · دوري رياضات إلكترونية',
      ),
      description: LocalizedText(
        'One of the most highly anticipated esports tournaments in MENA, '
            'recognized by players, audiences and brands.',
        'واحدة من أكثر البطولات ترقباً في المنطقة، يعرفها اللاعبون '
            'والجماهير والعلامات التجارية.',
      ),
      imageAsset: 'assets/images/home/warpros.png',
      accent: FwzColors.green,
      onAccent: FwzColors.deep,
    ),
    EventBrand(
      name: LocalizedText('Qabda', 'قبضة'),
      kicker: LocalizedText(
        'Since 2026 · Fighting games',
        'منذ 2026 · ألعاب القتال',
      ),
      description: LocalizedText(
        'The MENA region’s first gaming festival dedicated entirely to '
            'fighting games. 6 tournaments, 6 games, 6 champions.',
        'أول مهرجان ألعاب في المنطقة مخصص بالكامل لألعاب القتال. '
            '6 بطولات، 6 ألعاب، 6 أبطال.',
      ),
      imageAsset: 'assets/images/home/qabda.jpg',
      accent: FwzColors.blue,
      onAccent: FwzColors.deep,
    ),
  ];

  static const socials = <SocialLink>[
    SocialLink(
      name: 'LinkedIn',
      url: 'https://www.linkedin.com/company/fwz/',
      background: Color(0xFF0A66C2),
      foreground: Colors.white,
      iconPath:
          'M20.447 20.452h-3.554v-5.569c0-1.328-.027-3.037-1.852-3.037-1.853 '
          '0-2.136 1.445-2.136 2.939v5.667H9.351V9h3.414v1.561h.046c.477-.9 '
          '1.637-1.85 3.37-1.85 3.601 0 4.267 2.37 4.267 5.455v6.286zM5.337 '
          '7.433a2.062 2.062 0 1 1 0-4.125 2.062 2.062 0 0 1 0 4.125zM7.119 '
          '20.452H3.555V9h3.564v11.452zM22.225 0H1.771C.792 0 0 .774 0 '
          '1.729v20.542C0 23.227.792 24 1.771 24h20.451C23.2 24 24 23.227 24 '
          '22.271V1.729C24 .774 23.2 0 22.222 0h.003z',
    ),
    SocialLink(
      name: 'Instagram',
      url: 'https://www.instagram.com/fwz_esports/',
      background: Color(0xFFE4405F),
      foreground: Colors.white,
      iconPath:
          'M12 2.2c3.2 0 3.6 0 4.8.1 3.3.1 4.8 1.7 4.9 4.9.1 1.3.1 1.6.1 '
          '4.8s0 3.6-.1 4.8c-.1 3.2-1.7 4.8-4.9 4.9-1.3.1-1.6.1-4.8.1s-3.6 '
          '0-4.8-.1c-3.3-.1-4.8-1.7-4.9-4.9C2.2 15.6 2.2 15.2 2.2 12s0-3.6.1-4.8'
          'C2.4 3.9 3.9 2.4 7.2 2.3 8.4 2.2 8.8 2.2 12 2.2zM12 0C8.7 0 8.3 0 '
          '7.1.1 2.7.3.3 2.7.1 7.1 0 8.3 0 8.7 0 12s0 3.7.1 4.9c.2 4.4 2.6 6.8 '
          '7 7 1.2.1 1.6.1 4.9.1s3.7 0 4.9-.1c4.4-.2 6.8-2.6 7-7 .1-1.2.1-1.6.1-'
          '4.9s0-3.7-.1-4.9c-.2-4.4-2.6-6.8-7-7C15.7 0 15.3 0 12 0zm0 5.8a6.2 '
          '6.2 0 1 0 0 12.4 6.2 6.2 0 0 0 0-12.4zM12 16a4 4 0 1 1 0-8 4 4 0 0 '
          '1 0 8zm6.4-11.8a1.4 1.4 0 1 0 0 2.9 1.4 1.4 0 0 0 0-2.9z',
    ),
    SocialLink(
      name: 'Facebook',
      url: 'https://www.facebook.com/fwzesports',
      background: Color(0xFF1877F2),
      foreground: Colors.white,
      iconPath:
          'M9.101 23.691v-7.98H6.627v-3.667h2.474v-1.58c0-4.085 1.848-5.978 '
          '5.858-5.978.401 0 .955.042 1.468.103a8.68 8.68 0 0 1 1.141.195v3.325'
          'a8.623 8.623 0 0 0-.653-.036 26.805 26.805 0 0 0-.733-.009c-.707 '
          '0-1.259.096-1.675.309a1.686 1.686 0 0 0-.679.622c-.258.42-.374.995-'
          '.374 1.752v1.297h3.919l-.386 2.103-.287 1.564h-3.246v8.245C19.396 '
          '23.238 24 18.179 24 12.044c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 '
          '5.628 3.874 10.35 9.101 11.647Z',
    ),
    SocialLink(
      name: 'X',
      url: 'https://x.com/FWZ_Esports',
      background: Colors.white,
      foreground: Colors.black,
      iconPath:
          'M18.901 1.153h3.68l-8.04 9.19L24 22.846h-7.406l-5.8-7.584-6.638 '
          '7.584H.474l8.6-9.83L0 1.154h7.594l5.243 6.932ZM17.61 '
          '20.644h2.039L6.486 3.24H4.298Z',
    ),
    SocialLink(
      name: 'YouTube',
      url: 'https://www.youtube.com/@FWZ_Esports',
      background: Color(0xFFFF0000),
      foreground: Colors.white,
      iconPath:
          'M23.498 6.186a3.016 3.016 0 0 0-2.122-2.136C19.505 3.545 12 3.545 '
          '12 3.545s-7.505 0-9.377.505A3.017 3.017 0 0 0 .502 6.186C0 8.07 0 '
          '12 0 12s0 3.93.502 5.814a3.016 3.016 0 0 0 2.122 2.136c1.871.505 '
          '9.376.505 9.376.505s7.505 0 9.377-.505a3.015 3.015 0 0 0 2.122-2.136'
          'C24 15.93 24 12 24 12s0-3.93-.502-5.814zM9.545 15.568V8.432L15.818 '
          '12l-6.273 3.568z',
    ),
    SocialLink(
      name: 'TikTok',
      url: 'https://www.tiktok.com/@fwz_esports',
      background: Colors.white,
      foreground: Colors.black,
      iconPath:
          'M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 '
          '1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-'
          '.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 '
          '3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-'
          '1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 '
          '2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 '
          '4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 '
          '1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61'
          '.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-'
          '12.07z',
    ),
  ];
}
