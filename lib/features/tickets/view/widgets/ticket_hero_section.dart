import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/view/widgets/event_rules_sheet.dart';
import 'package:fwz/features/tickets/view/widgets/venue_details_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Event hero under the pinned top nav: title, description, dates, venue
/// (map link and details) and the event rules link.
class TicketHeroSection extends StatelessWidget {
  final TicketsModel model;
  final bool isDark;

  const TicketHeroSection({
    super.key,
    required this.model,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Event title
          Text(
            model.eventTitle,
            textAlign: TextAlign.center,
            style: context.eventText.style(EventTextKind.displayLg),
          ),
          SizedBox(height: 8.h),

          // Description
          Text(
            model.eventDescription,
            textAlign: TextAlign.center,
            style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: subText),
          ),
          SizedBox(height: 20.h),

          // Meta rows
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PhosphorIcon(
                    PhosphorIconsBold.calendarDots,
                    size: 18.r,
                    color: context.eventColors.actionPrimaryBg,
                  ),
                  SizedBox(width: 8.w),
                  _MetaPill(text: model.eventDates, isDark: isDark),
                ],
              ),
              if (model.venue != null) ...[
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsBold.mapPin,
                      size: 18.r,
                      color: context.eventColors.actionPrimaryBg,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: model.venueMapLink != null
                          ? _VenueLink(
                              name: model.venue!,
                              url: model.venueMapLink!,
                              isDark: isDark,
                            )
                          : Text(
                              model.venue!,
                              textAlign: TextAlign.center,
                              style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textPrimary),
                            ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () => VenueDetailsSheet.show(context, model),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: EdgeInsets.all(4.r),
                        child: PhosphorIcon(
                          PhosphorIconsBold.info,
                          size: 18.r,
                          color: context.eventColors.actionSecondaryFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (model.eventRules != null &&
                  model.eventRules!.trim().isNotEmpty) ...[
                SizedBox(height: 10.h),
                _EventRulesButton(rules: model.eventRules!, isDark: isDark),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Underlined venue name that opens the map link.
class _VenueLink extends StatelessWidget {
  final String name;
  final String url;
  final bool isDark;
  const _VenueLink({
    required this.name,
    required this.url,
    required this.isDark,
  });

  Future<void> _open() async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _open,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            textAlign: TextAlign.center,
            style: context.eventText.style(EventTextKind.labelLg).copyWith(decoration: TextDecoration.underline, decorationColor: context.eventColors.textPrimary, decorationThickness: 1.5),
          ),
          SizedBox(width: 6.w),
          Transform.flip(
            flipX: true,
            child: PhosphorIcon(
              PhosphorIconsFill.navigationArrow,
              size: 14,
              color: context.eventColors.actionSecondaryFg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bordered pill (the event dates).
class _MetaPill extends StatelessWidget {
  final String text;
  final bool isDark;
  const _MetaPill({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurface,
        border: Border.all(color: context.eventColors.borderDefault),
        borderRadius: context.eventRadii.full,
      ),
      child: Text(
        text,
        style: context.eventText.style(EventTextKind.bodyMd),
      ),
    );
  }
}

/// "Event Rules" link that opens EventRulesSheet.
class _EventRulesButton extends StatelessWidget {
  final String rules;
  final bool isDark;
  const _EventRulesButton({required this.rules, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: () => EventRulesSheet.show(context, rules: rules),
      behavior: HitTestBehavior.opaque,
      child: Text(
        l10n.eventRulesTitle,
        textAlign: TextAlign.center,
        style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.actionSecondaryFg, decoration: TextDecoration.none),
      ),
    );
  }
}
