import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Floating "N Added" pill that opens the request screen. No spinner
/// here; the stepper shows save progress.
class PrizesRequestFab extends StatelessWidget {
  /// Total units selected, not distinct prizes.
  final int count;
  final VoidCallback onTap;

  const PrizesRequestFab({super.key, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: p.actionPrimaryBg,
          borderRadius: context.eventRadii.full,
          boxShadow: [
            BoxShadow(
              color: p.primaryGlow,
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsBold.check,
              size: 18.r,
              color: p.textOnPrimary,
            ),
            SizedBox(width: 8.w),
            Text(
              l10n.prizesAddedCount(count).toUpperCase(),
              style: prizesHeadline(
                context,
                size: 14,
                weight: FontWeight.w700,
                color: p.textOnPrimary,
              )?.copyWith(letterSpacing: rtl ? 0 : 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
