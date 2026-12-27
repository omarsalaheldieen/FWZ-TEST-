import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/data/models/event/event_model.dart' show SponsorModel;
import 'package:material_ui/material_ui.dart';

/// Sponsor logos in fixed-width slots (like TicketSponsorsGrid).
class ActivationSponsorsGrid extends StatelessWidget {
  final List<SponsorModel> sponsors;
  final bool isDark;
  final double logoHeight;
  final int maxPerRow;

  const ActivationSponsorsGrid({
    super.key,
    required this.sponsors,
    required this.isDark,
    this.logoHeight = 22,
    this.maxPerRow = 4,
  });

  @override
  Widget build(BuildContext context) {
    final items = sponsors
        .map((s) => (sponsor: s, url: s.logoUrl(isDark)))
        .where((e) => e.url != null)
        .toList();

    if (items.isEmpty) return const SizedBox.shrink();

    final rows = <List<({SponsorModel sponsor, String? url})>>[];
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
                  ? EdgeInsets.only(top: 10.h)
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
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      // Decorative: hide the slot on error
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
