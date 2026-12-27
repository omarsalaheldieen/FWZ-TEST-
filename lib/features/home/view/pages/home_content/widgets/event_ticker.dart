import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/view/widgets/event_logo.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Home top strip: "FWZ Platform" and "Now hosting: {event}" with
/// blinking dots, plus the event logo when [showLogo].
class EventTicker extends StatelessWidget {
  /// Hosted event display name, e.g. "ESS · Event 06". Null while loading.
  final String? hostingLabel;
  final bool isLoading;
  final bool showLogo;

  const EventTicker({
    super.key,
    this.hostingLabel,
    this.isLoading = false,
    this.showLogo = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final height = showLogo ? 64.0 : 36.0;

    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: ShimmerBox(
          width: double.infinity,
          height: height.h,
          borderRadius: context.eventRadius.md,
        ),
      );
    }

    // Teal platform dot, brand hosting dot, secondary labels
    final platform = _Segment(
      dotColor: p.statusSuccessFg,
      label: l10n.homeTickerPlatform,
      ink: p.textSecondary,
    );
    final hosting = _Segment(
      dotColor: p.actionPrimaryBg,
      label: l10n.homeTickerHosting(hostingLabel ?? ''),
      ink: p.textSecondary,
      textAlign: TextAlign.end,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        height: height.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: p.bgSurface,
          borderRadius: context.eventRadii.md,
        ),
        child: showLogo
            // Logo always on the left, labels on the right (also in Arabic).
            ? Row(
                textDirection: TextDirection.ltr,
                children: [
                  EventLogo(
                    event: context.watch<EventProvider>().event,
                    width: 96,
                    height: 40,
                    alignment: Alignment.centerLeft,
                  ),
                  SizedBox(width: 20.w), // Space between logo and labels
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      textDirection: TextDirection.ltr,
                      children: [
                        platform,
                        SizedBox(height: 8.h),
                        hosting,
                      ],
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(flex: 0, child: platform),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: hosting,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final Color dotColor;
  final String label;
  final Color ink;
  final TextAlign textAlign;

  const _Segment({
    required this.dotColor,
    required this.label,
    required this.ink,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _BlinkingDot(color: dotColor),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(
            label,
            textAlign: textAlign,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.eventText.style(EventTextKind.buttonSm).copyWith(color: ink),
          ),
        ),
      ],
    );
  }
}

class _BlinkingDot extends StatefulWidget {
  final Color color;

  const _BlinkingDot({required this.color});

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.25, end: 1.0).animate(_controller),
      child: Container(
        width: 6.r,
        height: 6.r,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(3.r),
        ),
      ),
    );
  }
}
