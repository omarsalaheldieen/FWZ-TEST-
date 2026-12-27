import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Repeats an opacity animation forever (1 → [minOpacity] → 1).
class FwzPulse extends StatefulWidget {
  final Widget child;
  final Duration period;
  final double minOpacity;

  const FwzPulse({
    super.key,
    required this.child,
    required this.period,
    required this.minOpacity,
  });

  @override
  State<FwzPulse> createState() => _FwzPulseState();
}

class _FwzPulseState extends State<FwzPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period ~/ 2,
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: widget.minOpacity,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

/// Pink tag with a blinking white dot ("Live now", hero status).
class FwzLiveTag extends StatelessWidget {
  final String label;

  /// Shows the blinking dot (live states); off for plain kicker tags.
  final bool pulse;

  const FwzLiveTag({super.key, required this.label, this.pulse = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FwzColors.pink,
        borderRadius: BorderRadius.circular(FwzRadius.chip.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pulse) ...[
            FwzPulse(
              period: FwzMotion.blink,
              minOpacity: 0.2,
              child: Container(
                width: 6.r,
                height: 6.r,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SizedBox(width: 6.w),
          ],
          Text(
            FwzText.upper(label),
            style: FwzText.heading(
              context,
              size: 12,
              italic: false,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// L-shaped green bracket that pulses in a card corner.
class FwzCornerBracket extends StatelessWidget {
  final bool topStart;

  const FwzCornerBracket({super.key, required this.topStart});

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: FwzColors.green, width: 2);
    return IgnorePointer(
      child: FwzPulse(
        period: FwzMotion.pulse,
        minOpacity: 0.35,
        child: Container(
          width: 20.r,
          height: 20.r,
          decoration: BoxDecoration(
            border: topStart
                ? const Border(top: side, left: side)
                : const Border(bottom: side, right: side),
          ),
        ),
      ),
    );
  }
}

/// Rounded surface: fill, optional border and outer glow; clips its child.
class FwzRoundedBox extends StatelessWidget {
  final double radius;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final Color? glowColor;
  final double glowBlur;
  final Widget? child;

  const FwzRoundedBox({
    super.key,
    required this.radius,
    this.color,
    this.borderColor,
    this.borderWidth = 1,
    this.glowColor,
    this.glowBlur = 10,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius.r);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: borderWidth),
        boxShadow: glowColor == null
            ? null
            : [BoxShadow(color: glowColor!, blurRadius: glowBlur)],
      ),
      child: child,
    );
  }
}

/// The app's [CustomButton] in the events-home look: Chakra Petch italic,
/// uppercase, rounded.
CustomButton fwzActionButton(
  BuildContext context, {
  required String label,
  required VoidCallback? onPressed,
  IconData? icon,
  bool iconLeading = true,
  Color background = FwzColors.green,
  Color foreground = FwzColors.deep,
  Color? borderColor,
  double height = 48,
  double fontSize = 15,
  double letterSpacing = 1,
  EdgeInsetsGeometry? padding,
  bool italic = true,
  bool uppercase = true,
  bool shrinkWrap = false,
}) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return CustomButton(
    text: uppercase ? FwzText.upper(label) : label,
    onPressed: onPressed,
    icon: icon,
    iconLeading: iconLeading,
    iconSize: 18,
    buttonColor: background,
    textColor: foreground,
    borderColor: borderColor,
    height: height,
    borderRadius: FwzRadius.button,
    fontSize: fontSize,
    fontWeight: FontWeight.w700,
    letterSpacing: rtl ? 0 : letterSpacing,
    fontFamily: FwzText.display,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    padding: padding,
    shrinkWrap: shrinkWrap,
  );
}

/// Section title with an optional trailing text action.
class FwzV2SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const FwzV2SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = FwzPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            FwzText.upper(title),
            style: FwzText.heading(context, size: 20, color: palette.ink),
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Text(
                actionLabel!,
                style: FwzText.text(
                  context,
                  size: 13,
                  weight: FontWeight.w500,
                  color: palette.accentInk,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Days / hours / minutes / seconds until [target], ticking every second.
class FwzCountdown extends StatefulWidget {
  final DateTime target;

  const FwzCountdown({super.key, required this.target});

  @override
  State<FwzCountdown> createState() => _FwzCountdownState();
}

class _FwzCountdownState extends State<FwzCountdown> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var diff = widget.target.difference(DateTime.now());
    if (diff.isNegative) diff = Duration.zero;

    final values = [
      diff.inDays,
      diff.inHours % 24,
      diff.inMinutes % 60,
      diff.inSeconds % 60,
    ];
    final labels = [
      l10n.eventsHomeUnitDays,
      l10n.eventsHomeUnitHours,
      l10n.eventsHomeUnitMinutes,
      l10n.eventsHomeUnitSeconds,
    ];

    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) SizedBox(width: 6.w),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    values[i].toString().padLeft(2, '0'),
                    style:
                        FwzText.heading(
                          context,
                          size: 22,
                          italic: false,
                          height: 1,
                          color: i == 3 ? FwzColors.green : Colors.white,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    FwzText.upper(labels[i]),
                    style: FwzText.text(
                      context,
                      size: 10,
                      letterSpacing: 1,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
