import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Glowing card for the event happening now: weekday, date and venue of
/// today's day, else the nearest coming day.
class LiveNowCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const LiveNowCard({super.key, required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final day = event.currentOrNextDay(DateTime.now());
    final shownDate = day?.dateTime ?? DateTime.now();
    // Always the weekday ("Sunday"), for every live event: admins title
    // days freely ("Day Five", "test"), so the day's own title made cards
    // inconsistent. The title still shows inside the event.
    final dayLabel = DateFormat.EEEE(locale).format(shownDate);
    final date = DateFormat.yMMMMd(locale).format(shownDate);
    final venue = day?.venue?.name ?? event.defaultVenue?.name;
    final image = resolveImageUrl(event.bannerImage);

    return Semantics(
      button: true,
      label: '${l10n.eventsHomeTagLive}: ${event.title}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: FwzRoundedBox(
          radius: FwzRadius.card,
          color: FwzColors.plum,
          glowColor: FwzColors.pink.withValues(alpha: 0.3),
          child: Stack(
            children: [
              if (image != null)
                Positioned.fill(
                  child: AppNetworkImage(
                    imageUrl: image,
                    // The card is clipped by FwzRoundedBox: square shimmer.
                    placeholder: const ShimmerBox(
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 0,
                    ),
                    errorWidget: const SizedBox.shrink(),
                  ),
                ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        FwzColors.deep.withValues(alpha: 0.96),
                        FwzColors.deep.withValues(alpha: 0.96),
                        FwzColors.deep.withValues(alpha: 0.55),
                      ],
                      stops: const [0, 0.2, 1],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 0,
                bottom: 0,
                start: 0,
                width: 5,
                child: Container(
                  decoration: const BoxDecoration(
                    color: FwzColors.pink,
                    boxShadow: [
                      BoxShadow(color: FwzColors.pink, blurRadius: 12),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(26.w, 22.h, 22.w, 22.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FwzLiveTag(label: l10n.eventsHomeTagLive),
                    SizedBox(height: 12.h),
                    Text(
                      FwzText.upper(event.title),
                      style: FwzText.heading(
                        context,
                        size: 28,
                        height: 1.05,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _InfoRow(
                      icon: Icons.calendar_today,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: FwzText.upper(dayLabel),
                              style: FwzText.heading(
                                context,
                                size: 14,
                                letterSpacing: 1,
                                color: Colors.white,
                              ),
                            ),
                            TextSpan(text: ' · $date'),
                          ],
                        ),
                        style: _infoStyle(context),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    _InfoRow(
                      icon: Icons.place,
                      child: Text(
                        venue ?? l10n.eventsHomeVenueTba,
                        style: _infoStyle(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _infoStyle(BuildContext context) => FwzText.text(
    context,
    size: 14,
    color: Colors.white.withValues(alpha: 0.92),
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Widget child;

  const _InfoRow({required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.r, color: FwzColors.pink),
        SizedBox(width: 8.w),
        Expanded(child: child),
      ],
    );
  }
}
