import 'dart:ui' show ImageFilter;

import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Coming soon" treatment: blurs the child, blocks taps and centers a
/// ComingSoonBadge on top.
class ComingSoonBlur extends StatelessWidget {
  /// When true the section is fully live and the child is returned as-is.
  final bool live;

  /// Gaussian blur sigma (7 for activations and quests, 4 for the rest).
  final double sigma;

  final Widget child;

  const ComingSoonBlur({
    super.key,
    required this.live,
    required this.child,
    this.sigma = 4,
  });

  @override
  Widget build(BuildContext context) {
    if (live) return child;

    return Stack(
      alignment: Alignment.center,
      children: [
        IgnorePointer(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              // Clamp the blur sample at the widget's own edge so the
              // halo doesn't bleed onto neighbouring sections.
              tileMode: TileMode.decal,
            ),
            child: child,
          ),
        ),
        const ComingSoonBadge(),
      ],
    );
  }
}

/// Lock + "Coming Soon" pill on the event tokens (event home only):
/// frosted card fill, brand outline and glow, accent lock, primary text.
class ComingSoonBadge extends StatelessWidget {
  const ComingSoonBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        // Frosted over the blurred section: card colour of the mode
        color: p.bgSurface.withValues(alpha: 0.88),
        borderRadius: context.eventRadii.full,
        border: Border.all(color: p.actionPrimaryBg),
        boxShadow: [
          BoxShadow(
            color: p.actionPrimaryBg.withValues(alpha: 0.25),
            blurRadius: 16,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsBold.lockSimple,
            size: 16,
            color: p.textAccent,
          ),
          const SizedBox(width: 6),
          Text(
            l10n.comingSoon,
            style: context.eventText
                .style(EventTextKind.badgeWide)
                .copyWith(color: p.textPrimary),
          ),
        ],
      ),
    );
  }
}
