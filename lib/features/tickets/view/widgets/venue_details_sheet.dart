import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Venue description, rules and facilities (opened from the hero's venue
/// info icon or a ticket card).
class VenueDetailsSheet extends StatelessWidget {
  final String venueName;
  final String? venueDescription;
  final String? venueRules;
  final List<String> facilities;

  const VenueDetailsSheet._({
    required this.venueName,
    this.venueDescription,
    this.venueRules,
    this.facilities = const [],
  });

  /// Opens the sheet modally. Reads data directly from [TicketsModel].
  static Future<void> show(BuildContext context, TicketsModel model) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VenueDetailsSheet._(
        venueName: model.venue ?? '',
        venueDescription: model.venueDescription,
        venueRules: model.venueRules,
        facilities: model.venueFacilities,
      ),
    );
  }

  /// Opens the sheet from a ticket card where only raw strings are available.
  /// [facilities] is optional — day-level venues don't have a facilities list.
  static Future<void> showFromCard(
    BuildContext context, {
    required String venueName,
    String? venueDescription,
    String? venueRules,
    List<String> facilities = const [],
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VenueDetailsSheet._(
        venueName: venueName,
        venueDescription: venueDescription,
        venueRules: venueRules,
        facilities: facilities,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final sheetBg = context.eventColors.bgCanvas;
    final borderColor = context.eventColors.borderDefault;

    final hasDescription =
        venueDescription != null && venueDescription!.trim().isNotEmpty;
    final hasRules = venueRules != null && venueRules!.trim().isNotEmpty;
    final hasFacilities = facilities.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxxl),
        border: Border(
          top: BorderSide(color: borderColor.withValues(alpha: 0.4), width: 1),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 32.h,
      ),
      child: AppSafeArea(
        top: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
                decoration: BoxDecoration(
                  color: context.eventColors.textSecondary.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),

            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.venueDetailsTitle,
                          style: context.eventText.style(EventTextKind.titleMd),
                        ),
                      ],
                    ),
                  ),
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 28.r,
                      height: 28.r,
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.full,
                        border: Border.all(
                          width: 1,
                          color: context.eventColors.borderDefault,
                        ),
                      ),
                      child: Center(
                        child: PhosphorIcon(
                          PhosphorIconsBold.x,
                          size: 20.r,
                          color: context.eventColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Divider(
              height: 1,
              thickness: 1,
              color: borderColor.withValues(alpha: 0.3),
            ),
            SizedBox(height: 16.h),
            // Content
            if (!hasDescription && !hasRules && !hasFacilities)
              // Fallback: just show the venue name if API returned no text
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Text(
                  venueName,
                  style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: context.eventColors.textSecondary),
                ),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description
                      if (hasDescription) ...[
                        _SectionHeader(
                          icon: PhosphorIconsBold.info,
                          label: l10n.venueDetailsDescription,
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          venueDescription!,
                          style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: context.eventColors.textSecondary),
                        ),
                        if (hasRules || hasFacilities) SizedBox(height: 24.h),
                      ],

                      // Rules
                      if (hasRules) ...[
                        _SectionHeader(
                          icon: PhosphorIconsBold.shieldWarning,
                          label: l10n.venueDetailsRules,
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          venueRules!,
                          style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: context.eventColors.textSecondary),
                        ),
                        if (hasFacilities) SizedBox(height: 24.h),
                      ],

                      // Facilities
                      if (hasFacilities) ...[
                        _SectionHeader(
                          icon: PhosphorIconsBold.sparkle,
                          label: l10n.venueFacilities,
                        ),
                        SizedBox(height: 12.h),
                        _SheetFacilitiesRow(facilities: facilities),
                      ],

                      SizedBox(height: 8.h),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Facility icon chips (same style as the hero's facilities row).
class _SheetFacilitiesRow extends StatelessWidget {
  final List<String> facilities;
  const _SheetFacilitiesRow({required this.facilities});

  static PhosphorIconData? _iconFor(String facility) {
    switch (facility.toUpperCase()) {
      case 'RESTAURANT':
        return PhosphorIconsBold.forkKnife;
      case 'COMPLIMENTARY_DRINK':
        return PhosphorIconsBold.martini;
      case 'FREE_PARKING':
        return PhosphorIconsBold.car;
      case 'ATM':
        return PhosphorIconsBold.handDeposit;
      case 'WIFI':
        return PhosphorIconsBold.wifiHigh;
      case 'FIRST_AID':
        return PhosphorIconsBold.firstAidKit;
      case 'BACKSTAGE_ACCESS':
        return PhosphorIconsBold.microphoneStage;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chips = facilities
        .map((f) => _iconFor(f))
        .whereType<PhosphorIconData>()
        .toList();

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: chips.map((icon) {
        return Container(
          width: 40.r,
          height: 40.r,
          // Brand tint tile, icon/meta glyph
          decoration: BoxDecoration(
            color: context.eventColors.actionPrimaryBg.withValues(alpha: 0.10),
            borderRadius: context.eventRadii.md,
          ),
          child: Center(
            child: PhosphorIcon(
              icon,
              size: 24.r,
              color: context.eventColors.actionPrimaryBg,
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Section label ("About the Venue", "Venue Rules"); [icon] is not shown.
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: context.eventText.style(EventTextKind.labelLg),
        ),
      ],
    );
  }
}
