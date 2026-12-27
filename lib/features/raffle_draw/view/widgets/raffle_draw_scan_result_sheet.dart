import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Scan success sheet: prize, holder and Win/Lose/Report pills. Pops
/// with the pick, or null via Next Scan; it never resolves itself.
Future<String?> showRaffleDrawScanResultSheet(
  BuildContext context, {
  required RaffleDrawEntryModel entry,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RaffleDrawScanResultSheet(entry: entry),
  );
}

class _RaffleDrawScanResultSheet extends StatelessWidget {
  final RaffleDrawEntryModel entry;

  const _RaffleDrawScanResultSheet({required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sheetBg = context.appColors.background;
    final subText = context.appColors.inkMuted;
    final valueColor = context.appColors.ink;
    final cardBg = context.appColors.surfaceRaised;
    final cardBorder = context.appColors.border;
    final isPending = entry.isPending;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 12.h,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 20.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSecondaryContainer,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            const _RippleIcon(),
            SizedBox(height: 20.h),
            Text(
              l10n.raffleDrawScanVerifiedTitle.toUpperCase(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 22.sp,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              entry.prize?.name ?? l10n.raffleDrawScanVerifiedGeneric,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: subText,
                height: 1.5,
              ),
            ),
            SizedBox(height: 20.h),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: cardBg,
                border: Border.all(color: cardBorder),
                borderRadius: BorderRadius.circular(16.r),
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(width: 4.w, color: context.appColors.success),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.raffleDrawScanHolderLabel,
                              style: TextStyle(fontSize: 11.sp, color: subText),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              entry.user?.label ?? '\u2014',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w900,
                                color: valueColor,
                              ),
                            ),
                            if (isPending) ...[
                              SizedBox(height: 14.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: _ResolvePill(
                                      icon: PhosphorIconsBold.gameController,
                                      label: l10n.raffleDrawResolveWon,
                                      bg: context.appColors.success,
                                      fg: context.appColors.onAccent,
                                      onTap: () =>
                                          Navigator.of(context).pop('WON'),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: _ResolvePill(
                                      icon: PhosphorIconsBold.xCircle,
                                      label: l10n.raffleDrawResolveLost,
                                      bg: context.appColors.danger,
                                      fg: Colors.white,
                                      onTap: () =>
                                          Navigator.of(context).pop('LOST'),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              _ResolvePill(
                                icon: PhosphorIconsBold.speakerHigh,
                                label: l10n.raffleDrawReportButton,
                                bg: context.appColors.info.withValues(
                                  alpha: 0.18,
                                ),
                                fg: valueColor,
                                onTap: () =>
                                    Navigator.of(context).pop('REPORTED'),
                              ),
                            ] else ...[
                              SizedBox(height: 10.h),
                              _StatusBadge(status: entry.status),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(
                  PhosphorIconsBold.signIn,
                  size: 18.r,
                  color: context.appColors.onAccent,
                ),
                label: Text(
                  l10n.raffleDrawScanNextButton,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: context.appColors.onAccent,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

/// Concentric success ripple, the same recipe as ScanResultSheet's.
class _RippleIcon extends StatelessWidget {
  const _RippleIcon();

  @override
  Widget build(BuildContext context) {
    final accent = context.appColors.success;
    return SizedBox(
      width: 110.r,
      height: 110.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 110.r,
            height: 110.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.08),
            ),
          ),
          Container(
            width: 80.r,
            height: 80.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.14),
            ),
          ),
          Container(
            width: 50.r,
            height: 50.r,
            decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
            child: Icon(
              PhosphorIconsBold.checkCircle,
              color: Colors.white,
              size: 30.r,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolvePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  final bool fullWidth;

  const _ResolvePill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          vertical: 10.h,
          horizontal: fullWidth ? 0 : 16.w,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.r, color: fg),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w900,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final RaffleDrawEntryStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = switch (status) {
      RaffleDrawEntryStatus.won => context.appColors.success,
      RaffleDrawEntryStatus.reported => context.appColors.info,
      _ => context.appColors.danger,
    };
    final label = switch (status) {
      RaffleDrawEntryStatus.won => l10n.raffleWonPill,
      RaffleDrawEntryStatus.reported => l10n.raffleDrawStatusReported,
      _ => l10n.raffleLostPill,
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}
