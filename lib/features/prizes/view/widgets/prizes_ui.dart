import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

bool _rtl(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl;

/// Headline face: the theme's display face.
TextStyle? prizesHeadline(
  BuildContext context, {
  required double size,
  Color? color,
  FontWeight weight = FontWeight.w800,
}) {
  return context.eventText
      .style(EventTextKind.displayFor(size))
      .copyWith(color: color ?? context.eventColors.textPrimary);
}

/// Small uppercase label ("AVAILABLE POINTS", "AVAILABLE PRIZES").
TextStyle? prizesKicker(BuildContext context) {
  return context.eventText
      .style(EventTextKind.badge)
      .copyWith(color: context.eventColors.textTertiary);
}

/// Uppercase pill label (tier, "SOLD OUT", "2/2 REDEEMED").
TextStyle? prizesPillLabel(BuildContext context, Color color) {
  return context.eventText.style(EventTextKind.badge).copyWith(color: color);
}

/// Points value + yellow bolt; [muted] for dimmed, unaffordable or zero.
class PrizePoints extends StatelessWidget {
  final int points;
  final bool muted;

  /// Headline face for big figures (balance, total, sheet price); body
  /// bold for cards and rows.
  final bool headline;
  final double size;
  final double boltSize;

  const PrizePoints({
    super.key,
    required this.points,
    this.muted = false,
    this.headline = false,
    this.size = 13,
    this.boltSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final valueColor = muted ? p.textTertiary : p.statusSuccessFg;
    final style = headline
        ? prizesHeadline(context, size: size, color: valueColor)
        : context.eventText
              .style(EventTextKind.labelLg)
              .copyWith(color: valueColor);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            '$points',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        SizedBox(width: 4.w),
        PhosphorIcon(
          PhosphorIconsFill.lightning,
          size: boltSize.r,
          color: muted ? p.textTertiary : p.statusWarningFg,
        ),
      ],
    );
  }
}

enum PrizesAlertTone { info, warning, danger }

/// Inline alert: tinted card with an icon tile, optional title and body.
class PrizesInlineAlert extends StatelessWidget {
  final PrizesAlertTone tone;
  final String? title;
  final String message;

  const PrizesInlineAlert({
    super.key,
    required this.tone,
    required this.message,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final (
      Color accent,
      Color bg,
      Color border,
      IconData icon,
    ) = switch (tone) {
      PrizesAlertTone.info => (
        p.statusInfoFg,
        p.statusInfoBg,
        p.statusInfoBorder,
        PhosphorIconsRegular.info,
      ),
      PrizesAlertTone.warning => (
        p.statusWarningFg,
        p.statusWarningBg,
        p.statusWarningBorder,
        PhosphorIconsRegular.warningCircle,
      ),
      PrizesAlertTone.danger => (
        p.statusDangerFg,
        p.statusDangerBg,
        p.statusDangerBorder,
        PhosphorIconsRegular.xCircle,
      ),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: title == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: context.eventRadii.md,
            ),
            child: PhosphorIcon(icon, size: 20.r, color: accent),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: context.eventText
                        .style(EventTextKind.labelMd)
                        .copyWith(color: p.textPrimary),
                  ),
                  SizedBox(height: 2.h),
                ],
                Text(
                  message,
                  style: context.eventText
                      .style(EventTextKind.bodySm)
                      .copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum PrizesButtonKind { primary, secondary, danger }

/// 56-high, radius-15 action button on [CustomButton] with an uppercase
/// label.
class PrizesButton extends StatelessWidget {
  final String text;
  final PrizesButtonKind kind;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final bool isLoading;

  const PrizesButton({
    super.key,
    required this.text,
    this.kind = PrizesButtonKind.primary,
    this.onPressed,
    this.isEnabled = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final (Color bg, Color fg, Color? border) = switch (kind) {
      PrizesButtonKind.primary => (p.actionPrimaryBg, p.textOnPrimary, null),
      PrizesButtonKind.danger => (p.statusDangerFg, p.textOnStatus, null),
      PrizesButtonKind.secondary => (
        p.stateHover,
        p.textPrimary,
        p.borderStrong,
      ),
    };

    return CustomButton(
      text: text.toUpperCase(),
      onPressed: onPressed,
      isEnabled: isEnabled,
      isLoading: isLoading,
      buttonColor: bg,
      textColor: fg,
      borderColor: border,
      borderWidth: 1.5,
      height: 56,
      fontSize: 15,
      fontWeight: FontWeight.w700,
      letterSpacing: _rtl(context) ? 0 : 1,
      fontFamily: Theme.of(context).textTheme.displaySmall?.fontFamily,
    );
  }
}

/// Round status icon at the top of sheets and the confirmed screen.
class PrizesMedallion extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final Color fill;
  final Color border;
  final double size;

  const PrizesMedallion({
    super.key,
    required this.icon,
    required this.accent,
    required this.fill,
    required this.border,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: context.eventRadii.full,
        border: Border.all(color: border),
      ),
      child: PhosphorIcon(icon, size: (size * 0.45).r, color: accent),
    );
  }
}

/// 34-px outlined circle button (back / close).
class PrizesCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  /// Over artwork: white icon and border on a scrim, in both modes.
  final bool onMedia;

  const PrizesCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.onMedia = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final fg = onMedia ? MediaColors.text : p.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.r,
        height: 34.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.full,
          color: onMedia ? MediaColors.scrim72 : null,
          border: Border.all(
            color: onMedia ? MediaColors.text : p.borderStrong,
            width: 1.5,
          ),
        ),
        child: PhosphorIcon(icon, size: 18.r, color: fg),
      ),
    );
  }
}

/// Sheet drag handle (surface/track).
class PrizesSheetHandle extends StatelessWidget {
  const PrizesSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 50.w,
        height: 5.h,
        decoration: BoxDecoration(
          color: context.eventColors.bgSurfaceRaised,
          borderRadius: context.eventRadii.full,
        ),
      ),
    );
  }
}
