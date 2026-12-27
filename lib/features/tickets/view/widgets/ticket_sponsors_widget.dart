import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:material_ui/material_ui.dart';

/// Sponsor logos in rows of [maxPerRow] (TicketDetailSheet). Logos without a
/// URL for the theme are skipped; failed loads are hidden.
class TicketSponsorsGrid extends StatelessWidget {
  final List<TicketSponsor> sponsors;
  final bool isDark;
  final double logoHeight;
  final int maxPerRow;

  const TicketSponsorsGrid({
    super.key,
    required this.sponsors,
    required this.isDark,
    this.logoHeight = 32,
    this.maxPerRow = 4,
  });

  @override
  Widget build(BuildContext context) {
    final items = sponsors
        .map((s) => (sponsor: s, url: s.logoUrl(isDark)))
        .where((e) => e.url != null)
        .toList();

    if (items.isEmpty) return const SizedBox.shrink();

    // Split into rows of maxPerRow
    final rows = <List<({TicketSponsor sponsor, String? url})>>[];
    for (int i = 0; i < items.length; i += maxPerRow) {
      rows.add(items.sublist(i, (i + maxPerRow).clamp(0, items.length)));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = constraints.maxWidth / maxPerRow;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: rows.asMap().entries.map((rowEntry) {
            final row = rowEntry.value;
            return Padding(
              padding: rowEntry.key > 0
                  ? EdgeInsets.only(top: 15.h)
                  : EdgeInsets.zero,
              child: Row(
                mainAxisAlignment: row.length < maxPerRow
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.center,
                children: row.map((e) {
                  return SizedBox(
                    width: slotWidth,
                    height: logoHeight.h,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6.w),
                      // Decorative: hide on error, no broken image
                      child: AppNetworkImage(
                        imageUrl: e.url,
                        fit: BoxFit.contain,
                        width: slotWidth,
                        height: logoHeight.h,
                        errorWidget: const SizedBox.shrink(),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
