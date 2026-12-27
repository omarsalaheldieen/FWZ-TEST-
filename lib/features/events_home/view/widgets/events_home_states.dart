import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/features/events_home/view/widgets/events_hero_carousel.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Hero-sized shimmer while the hero banners load.
class EventsHeroSkeleton extends StatelessWidget {
  const EventsHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = FwzPalette.of(context);
    return AppShimmer(
      child: SizedBox(
        height: EventsHeroCarousel.height.h,
        child: FwzRoundedBox(radius: FwzRadius.card, color: palette.surface),
      ),
    );
  }
}

/// Skeleton for the event sections while events load: a section title and
/// three upcoming rows. The hero has its own [EventsHeroSkeleton].
class EventsHomeSkeleton extends StatelessWidget {
  const EventsHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = FwzPalette.of(context);
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: 180.w,
              height: 20.h,
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(FwzRadius.chip.r),
              ),
            ),
          ),
          for (var i = 0; i < 3; i++) ...[
            SizedBox(height: 12.h),
            SizedBox(
              height: 72.h,
              child: FwzRoundedBox(
                radius: FwzRadius.tile,
                color: palette.surface,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Message card with an optional action, used for error and empty states.
class EventsHomeMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EventsHomeMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  factory EventsHomeMessage.error(
    BuildContext context, {
    required AppError? error,
    required VoidCallback onRetry,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return EventsHomeMessage(
      icon: Icons.wifi_off_rounded,
      title: l10n.eventsHomeErrorTitle,
      message: error != null
          ? AppErrorMapper.map(error, context)
          : l10n.eventsHomeErrorMessage,
      actionLabel: l10n.eventsHomeRetry,
      onAction: onRetry,
    );
  }

  factory EventsHomeMessage.empty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EventsHomeMessage(
      icon: Icons.event_busy_rounded,
      title: l10n.eventsHomeEmptyTitle,
      message: l10n.eventsHomeEmptyMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = FwzPalette.of(context);
    return FwzRoundedBox(
      radius: FwzRadius.card,
      color: palette.surface,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
        child: Column(
          children: [
            Icon(icon, size: 44.r, color: FwzColors.pink),
            SizedBox(height: 16.h),
            Text(
              FwzText.upper(title),
              textAlign: TextAlign.center,
              style: FwzText.heading(context, size: 20, color: palette.ink),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: FwzText.text(
                context,
                size: 14,
                height: 1.5,
                color: palette.inkAlpha(0.7),
              ),
            ),
            if (actionLabel != null) ...[
              SizedBox(height: 20.h),
              fwzActionButton(
                context,
                label: actionLabel!,
                icon: Icons.refresh,
                onPressed: onAction,
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                shrinkWrap: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
