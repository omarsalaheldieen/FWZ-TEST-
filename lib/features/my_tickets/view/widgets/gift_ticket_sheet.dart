import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/custom_text_field.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/avatar_image.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/ticket/ticket_transfer_model.dart';
import 'package:fwz/features/my_tickets/view/widgets/gift_scan_qr_page.dart';
import 'package:fwz/features/my_tickets/view/widgets/ticket_sheet_header.dart';
import 'package:fwz/features/my_tickets/view_model/gift_ticket_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Display fields for the ticket being gifted.
class GiftTicketSummary {
  final String eventName;
  final String tierAndDate;
  final String priceLabel;

  /// Ticket type icon color, so tiers read distinct.
  final Color tierColor;

  const GiftTicketSummary({
    required this.eventName,
    required this.tierAndDate,
    required this.priceLabel,
    required this.tierColor,
  });
}

/// "Gift This Ticket" sheet: choose QR or username, verify the recipient via
/// recipient-preview, confirm, then transfer.
class GiftTicketSheet extends StatelessWidget {
  final String userTicketId;
  final GiftTicketSummary summary;

  const GiftTicketSheet._({required this.userTicketId, required this.summary});

  /// True only after a completed transfer; the caller then refreshes the list
  /// and closes the stale detail sheet.
  static Future<bool> show(
    BuildContext context, {
    required String userTicketId,
    required GiftTicketSummary summary,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.none,
      useSafeArea: false,
      isDismissible: false,
      enableDrag: false,
      builder: (_) =>
          GiftTicketSheet._(userTicketId: userTicketId, summary: summary),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GiftTicketViewModel>(
      create: (_) => GiftTicketViewModel(userTicketId: userTicketId),
      child: _GiftTicketBody(summary: summary),
    );
  }
}

// Body: picks the step and owns the sheet chrome
class _GiftTicketBody extends StatelessWidget {
  final GiftTicketSummary summary;
  const _GiftTicketBody({required this.summary});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Subtracted from the cap so fields can scroll clear of the keyboard.
    final keyboardInset = media.viewInsets.bottom;
    // Keep the sheet's top edge below the status bar.
    final maxHeight =
        math.min(
          media.size.height * 2,
          media.size.height - media.padding.top - 16.h,
        ) -
        keyboardInset;
    final bg = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => context.appColors.background,
    );
    final vm = context.watch<GiftTicketViewModel>();

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: GestureDetector(
        // Tapping empty space dismisses the keyboard.
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: context.eventRadii.topOr(
              EventRadiusToken.xxxl,
              fwz: 24,
            ),
          ),
          child: AppSafeArea(
            pinnedButton: true,
            child: Stack(
              children: [
                SingleChildScrollView(
                  // Bottom padding grows with the keyboard; AppSafeArea
                  // owns the device inset.
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    20.h,
                    20.w,
                    8.h + keyboardInset,
                  ),
                  child: switch (vm.step) {
                    GiftStep.chooseMethod => _ChooseMethodStep(
                      summary: summary,
                    ),
                    GiftStep.enterUsername => _EnterUsernameStep(
                      summary: summary,
                    ),
                    GiftStep.confirm => _ConfirmStep(summary: summary),
                    GiftStep.success => const _SuccessStep(),
                  },
                ),
                // Covers the sheet while the recipient preview runs
                // (e.g. right after a QR scan).
                if (vm.isPreviewing)
                  Positioned.fill(
                    child: Container(
                      color: bg.withValues(alpha: 0.9),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FwzSpinner(size: 40.r),
                          SizedBox(height: 12.h),
                          Text(
                            AppLocalizations.of(
                              context,
                            )!.giftVerifyingRecipient,
                            style: context.eventText.or(
                              EventTextKind.labelMd,
                              fwz: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Ticket summary card ("You're gifting")
class _TicketSummaryCard extends StatelessWidget {
  final GiftTicketSummary summary;
  const _TicketSummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final bg = context
        .eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info)
        .withValues(alpha: 0.14);
    final border = context.eventColorOr(
      (p) => p.statusInfoFg,
      fwz: () => context.appColors.info,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.giftYoureGiftingLabel,
            style: context.eventText.or(
              EventTextKind.bodySm,
              fwz: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  summary.eventName,
                  style: context.eventText.or(
                    EventTextKind.labelLg,
                    fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 16.sp,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                summary.priceLabel,
                style: context.eventText.or(
                  EventTextKind.labelLg,
                  fwz: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 16.sp,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              PhosphorIcon(
                PhosphorIconsFill.ticket,
                size: 14.r,
                color: summary.tierColor,
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  summary.tierAndDate,
                  style: context.eventText
                      .or(
                        EventTextKind.bodySm,
                        fwz: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12.sp,
                          color: context.eventColorOr(
                            (p) => p.textSecondary,
                            fwz: () => theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      )
                      ?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Warning card (amber)
class _WarningCard extends StatelessWidget {
  final String title;
  final String body;

  const _WarningCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = context
        .eventColorOr(
          (p) => p.statusWarningFg,
          fwz: () => context.appColors.warning,
        )
        .withValues(alpha: 0.14);
    final border = context.eventColorOr(
      (p) => p.statusWarningFg,
      fwz: () => context.appColors.warning,
    );
    final text = context.eventColorOr(
      (p) => p.statusWarningFg,
      fwz: () => context.appColors.warning,
    );
    final icon = context.eventColorOr(
      (p) => p.statusWarningFg,
      fwz: () => context.appColors.warning,
    );
    final iconBg = context
        .eventColorOr(
          (p) => p.statusWarningFg,
          fwz: () => context.appColors.warning,
        )
        .withValues(alpha: 0.14);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
            ),
            child: PhosphorIcon(
              PhosphorIconsBold.warning,
              size: 24.r,
              color: icon,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.eventText
                      .or(
                        EventTextKind.labelLg,
                        fwz: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: text,
                          fontSize: 14.sp,
                        ),
                      )
                      ?.copyWith(color: text),
                ),
                SizedBox(height: 2.h),
                Text(
                  body,
                  style: context.eventText
                      .or(
                        EventTextKind.bodySm,
                        fwz: theme.textTheme.bodySmall?.copyWith(
                          color: text,
                          height: 1.4,
                        ),
                      )
                      ?.copyWith(color: text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Step 1: choose method
class _ChooseMethodStep extends StatelessWidget {
  final GiftTicketSummary summary;
  const _ChooseMethodStep({required this.summary});

  Future<void> _scanQr(BuildContext context) async {
    final vm = context.read<GiftTicketViewModel>();
    final result = await GiftScanQrPage.show(context);
    if (result == null) return; // user backed out
    if (!context.mounted) return;
    if (result == GiftScanQrPage.kSwitchToUsername) {
      vm.goToUsernameStep();
      return;
    }

    // Verify the scanned code first; on failure offer "Scan Again".
    final ok = await vm.previewQr(context, result);
    if (!context.mounted) return;
    if (!ok) {
      await _showQrErrorSheet(context, vm.qrPreviewError);
    }
  }

  Future<void> _showQrErrorSheet(BuildContext context, String? message) async {
    final l10n = AppLocalizations.of(context)!;
    final retry = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QrErrorSheet(message: message ?? l10n.errorGeneral),
    );
    if (retry == true && context.mounted) {
      await _scanQr(context); // reopen the scanner
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.read<GiftTicketViewModel>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TicketSheetHeader(
          title: l10n.giftMethodTitle,
          onClose: () => Navigator.of(context).pop(false),
        ),
        SizedBox(height: 20.h),
        _TicketSummaryCard(summary: summary),
        SizedBox(height: 20.h),
        Text(
          l10n.giftMethodQuestion,
          style: context.eventText.or(
            EventTextKind.titleMd,
            fwz: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 18.sp,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          l10n.giftMethodSubtitle,
          style: context.eventText
              .or(
                EventTextKind.bodySm,
                fwz: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13.sp,
                  color: context.eventColorOr(
                    (p) => p.textSecondary,
                    fwz: () => theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              )
              ?.copyWith(
                color: context.eventColorOr(
                  (p) => p.textSecondary,
                  fwz: () => theme.colorScheme.onSecondaryContainer,
                ),
              ),
        ),
        SizedBox(height: 16.h),
        _MethodOptionCard(
          icon: PhosphorIconsBold.qrCode,
          title: l10n.giftMethodQrTitle,
          subtitle: l10n.giftMethodQrSubtitle,
          badge: l10n.giftMethodQrBadge,
          onTap: () => _scanQr(context),
        ),
        SizedBox(height: 14.h),
        Row(
          children: [
            Expanded(
              child: Divider(
                color: context.eventColorOr(
                  (p) => p.borderDefault,
                  fwz: () => theme.colorScheme.outline,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(
                l10n.giftOrDivider,
                style: context.eventText
                    .or(
                      EventTextKind.badgeWide,
                      fwz: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    )
                    ?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
              ),
            ),
            Expanded(
              child: Divider(
                color: context.eventColorOr(
                  (p) => p.borderDefault,
                  fwz: () => theme.colorScheme.outline,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        _MethodOptionCard(
          icon: PhosphorIconsBold.at,
          title: l10n.giftMethodUsernameTitle,
          subtitle: l10n.giftMethodUsernameSubtitle,
          onTap: vm.goToUsernameStep,
        ),
        SizedBox(height: 20.h),
        _WarningCard(title: l10n.giftWarningTitle, body: l10n.giftWarningBody),
      ],
    );
  }
}

class _MethodOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  const _MethodOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconBg = context.eventColorOr(
      (p) => p.bgSurfaceRaised,
      fwz: () => context.appColors.tile,
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: context.eventColorOr(
            (p) => p.bgSurfaceRaised,
            fwz: () => context.appColors.tile,
          ),
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
          border: Border.all(
            color: context.eventColorOr(
              (p) => p.borderDefault,
              fwz: () => theme.colorScheme.outline,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56.r,
              height: 56.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.lg,
                  fwz: 12,
                ),
              ),
              child: PhosphorIcon(
                icon,
                size: 28.r,
                color: context.eventColorOr(
                  (p) => p.textAccent,
                  fwz: () => Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.eventText.or(
                      EventTextKind.labelLg,
                      fwz: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: context.eventText
                        .or(
                          EventTextKind.bodySm,
                          fwz: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            color: context.eventColorOr(
                              (p) => p.textSecondary,
                              fwz: () => theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        )
                        ?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.textSecondary,
                            fwz: () => theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                  ),
                  if (badge != null) ...[
                    SizedBox(height: 6.h),
                    _RecommendedPill(label: badge!),
                  ],
                ],
              ),
            ),
            PhosphorIcon(
              PhosphorIconsBold.arrowRight,
              size: 16.r,
              color: context.eventColorOr(
                (p) => p.textSecondary,
                fwz: () => theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendedPill extends StatelessWidget {
  final String label;
  const _RecommendedPill({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = context
        .eventColorOr(
          (p) => p.statusSuccessFg,
          fwz: () => context.appColors.success,
        )
        .withValues(alpha: 0.14);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 12),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => theme.colorScheme.secondary,
          ),
          width: 1,
        ),
      ),
      child: Text(
        '\u25cf $label',
        style: context.eventText
            .or(
              EventTextKind.badge,
              fwz: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: context.eventColorOr(
                  (p) => p.actionPrimaryBg,
                  fwz: () => theme.colorScheme.secondary,
                ),
              ),
            )
            ?.copyWith(
              color: context.eventColorOr(
                (p) => p.actionPrimaryBg,
                fwz: () => theme.colorScheme.secondary,
              ),
            ),
      ),
    );
  }
}

// QR preview error sheet: "Scan Again" or close
class _QrErrorSheet extends StatelessWidget {
  final String message;
  const _QrErrorSheet({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final bg = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => context.appColors.background,
    );

    return AppSafeArea(
      pinnedButton: true,
      child: Container(
        // Small bottom gap; AppSafeArea owns the device inset.
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 8.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context
                    .eventColorOr(
                      (p) => p.statusWarningFg,
                      fwz: () => context.appColors.warning,
                    )
                    .withValues(alpha: 0.14),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
              child: PhosphorIcon(
                PhosphorIconsBold.qrCode,
                size: 32.r,
                color: context.eventColorOr(
                  (p) => p.statusWarningFg,
                  fwz: () => context.appColors.warning,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.giftRecipientNotFoundTitle,
              style: context.eventText.or(
                EventTextKind.titleMd,
                fwz: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 18.sp,
                ),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.bodySmLoose,
                    fwz: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.sp,
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  )
                  ?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
            ),
            SizedBox(height: 20.h),
            CustomButton(
              text: l10n.giftScanAgainButton,
              icon: PhosphorIconsBold.qrCode,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            SizedBox(height: 10.h),
            SizedBox(
              width: double.infinity,
              height: 44.h,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  l10n.close,
                  style: context.eventText
                      .or(
                        EventTextKind.buttonLg,
                        fwz: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: context.eventColorOr(
                            (p) => p.textSecondary,
                            fwz: () => theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      )
                      ?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Step 2: enter username
class _EnterUsernameStep extends StatelessWidget {
  final GiftTicketSummary summary;
  const _EnterUsernameStep({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<GiftTicketViewModel>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TicketSheetHeader(
          title: l10n.giftMethodTitle,
          onBack: vm.backToMethodChoice,
          onClose: () => Navigator.of(context).pop(false),
        ),
        SizedBox(height: 20.h),
        _TicketSummaryCard(summary: summary),
        SizedBox(height: 20.h),
        CustomTextField(
          label: l10n.giftUsernameLabel,
          hint: l10n.giftUsernameHint,
          icon: PhosphorIconsBold.at,
          validator: null,
          controller: vm.usernameController,
        ),
        SizedBox(height: 6.h),
        Text(
          l10n.giftUsernameCaseInsensitive,
          style: context.eventText
              .or(
                EventTextKind.metaMedium,
                fwz: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w900,
                  color: context.eventColorOr(
                    (p) => p.statusInfoFg,
                    fwz: () => context.appColors.info,
                  ),
                ),
              )
              ?.copyWith(
                color: context.eventColorOr(
                  (p) => p.statusInfoFg,
                  fwz: () => context.appColors.info,
                ),
              ),
        ),
        if (vm.usernameError != null) ...[
          SizedBox(height: 8.h),
          Text(
            vm.usernameError!,
            style: context.eventText
                .or(
                  EventTextKind.bodySm,
                  fwz: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: context.eventColorOr(
                      (p) => p.statusDangerFg,
                      fwz: () => theme.colorScheme.error,
                    ),
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.statusDangerFg,
                    fwz: () => theme.colorScheme.error,
                  ),
                ),
          ),
        ],
        SizedBox(height: 24.h),
        CustomButton(
          text: l10n.giftContinueButton,
          isEnabled: vm.canContinueUsername,
          isLoading: vm.isPreviewing,
          onPressed: () => vm.confirmUsername(context),
        ),
      ],
    );
  }
}

// Step 3: confirm
class _ConfirmStep extends StatelessWidget {
  final GiftTicketSummary summary;
  const _ConfirmStep({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<GiftTicketViewModel>();
    final me = context.watch<UserProvider>().user;
    final isQr = vm.method == TicketTransferMethod.qr;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TicketSheetHeader(
          title: l10n.giftConfirmTitle,
          onBack: isQr ? vm.backToMethodChoice : vm.backToUsernameEntry,
          onClose: () => Navigator.of(context).pop(false),
        ),
        SizedBox(height: 20.h),

        // From: the logged-in user
        _SectionLabel(text: l10n.giftFromLabel),
        SizedBox(height: 8.h),
        _PersonRow(
          avatar: AvatarImage(size: 44.r, iconSize: 22.r),
          title: me?.displayName.isNotEmpty == true
              ? me!.displayName
              : (me?.username ?? ''),
          subtitle: me?.username != null ? '@${me!.username}' : null,
        ),
        SizedBox(height: 4.h),
        const Center(child: _TransferBadge()),
        SizedBox(height: 4.h),

        // To: the verified recipient
        _SectionLabel(text: l10n.giftToLabel),
        SizedBox(height: 8.h),
        _PersonRow(
          avatar: _RecipientAvatar(
            avatarUrl: vm.verifiedRecipient?.avatar,
            icon: isQr ? PhosphorIconsBold.qrCode : PhosphorIconsBold.at,
          ),
          title: vm.verifiedRecipient?.displayName.isNotEmpty == true
              ? vm.verifiedRecipient!.displayName
              : (isQr
                    ? l10n.giftConfirmQrMethodLabel
                    : '@${vm.usernameController.text.trim()}'),
          subtitle: l10n.verified,
        ),
        SizedBox(height: 20.h),

        _SectionLabel(text: l10n.giftTheTicketLabel),
        SizedBox(height: 8.h),
        _TicketSummaryCard(summary: summary),
        SizedBox(height: 20.h),

        _WarningCard(
          title: l10n.giftConfirmPermanentTitle,
          body: l10n.giftConfirmPermanentBody,
        ),
        if (vm.error != null) ...[
          SizedBox(height: 12.h),
          Text(
            vm.error!,
            style: context.eventText
                .or(
                  EventTextKind.bodySm,
                  fwz: theme.textTheme.bodySmall?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.statusDangerFg,
                      fwz: () => theme.colorScheme.error,
                    ),
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.statusDangerFg,
                    fwz: () => theme.colorScheme.error,
                  ),
                ),
          ),
        ],
        SizedBox(height: 20.h),
        CustomButton(
          text: l10n.giftSendButton,
          isLoading: vm.isSubmitting,
          onPressed: () => vm.submit(context),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: context.eventText
          .or(
            EventTextKind.labelMd,
            fwz: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 12.sp,
              color: context.eventColorOr(
                (p) => p.textSecondary,
                fwz: () => context.appColors.inkMuted,
              ),
            ),
          )
          ?.copyWith(
            color: context.eventColorOr(
              (p) => p.textSecondary,
              fwz: () => context.appColors.inkMuted,
            ),
          ),
    );
  }
}

/// Identity row (avatar, name, optional subtitle) for the FROM and TO rows.
class _PersonRow extends StatelessWidget {
  final Widget avatar;
  final String title;
  final String? subtitle;

  const _PersonRow({required this.avatar, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.bgSurfaceRaised,
          fwz: () => context.appColors.tile,
        ),
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => theme.colorScheme.outline,
          ),
        ),
      ),
      child: Row(
        children: [
          avatar,
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.eventText.or(
                    EventTextKind.labelLg,
                    fwz: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 14.sp,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle!,
                    style: context.eventText
                        .or(
                          EventTextKind.bodySm,
                          fwz: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.sp,
                            color: subText,
                          ),
                        )
                        ?.copyWith(color: subText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Recipient avatar from recipient-preview, falling back to the method icon.
class _RecipientAvatar extends StatelessWidget {
  final String? avatarUrl;
  final IconData icon;
  const _RecipientAvatar({required this.avatarUrl, required this.icon});

  @override
  Widget build(BuildContext context) {
    final bg = context.eventColorOr(
      (p) => p.bgSurfaceRaised,
      fwz: () => context.appColors.tile,
    );
    final iconColor = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );

    return AppNetworkImage(
      imageUrl: avatarUrl,
      width: 44.r,
      height: 44.r,
      fit: BoxFit.cover,
      borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
      errorWidget: Container(
        width: 44.r,
        height: 44.r,
        color: bg,
        child: Icon(icon, size: 20.r, color: iconColor),
      ),
    );
  }
}

/// Gift badge between the FROM and TO rows.
class _TransferBadge extends StatelessWidget {
  const _TransferBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = context.eventColorOr(
      (p) => p.bgSurfaceRaised,
      fwz: () => context.appColors.tile,
    );

    return Container(
      width: 50.r,
      height: 50.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: PhosphorIcon(
        PhosphorIconsBold.gift,
        size: 32.r,
        color: context.eventColorOr(
          (p) => p.actionPrimaryBg,
          fwz: () => theme.colorScheme.secondary,
        ),
      ),
    );
  }
}

// Step 4: success
class _SuccessStep extends StatelessWidget {
  const _SuccessStep();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<GiftTicketViewModel>();
    final result = vm.result;
    final recipientName = result?.recipient.displayName ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 12.h),
        Container(
          width: 88.r,
          height: 88.r,
          decoration: BoxDecoration(
            color: context
                .eventColorOr(
                  (p) => p.statusSuccessFg,
                  fwz: () => context.appColors.success,
                )
                .withValues(alpha: 0.14),
            borderRadius: context.eventRadii.or(
              EventRadiusToken.full,
              fwz: 999,
            ),
          ),
          child: Icon(
            PhosphorIconsFill.checkCircle,
            color: context.eventColorOr(
              (p) => p.actionPrimaryBg,
              fwz: () => theme.colorScheme.secondary,
            ),
            size: 56.r,
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          l10n.giftSuccessTitle,
          style: context.eventText.or(
            EventTextKind.titleLg,
            fwz: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 22.sp,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          l10n.giftSuccessMessage(recipientName),
          textAlign: TextAlign.center,
          style: context.eventText
              .or(
                EventTextKind.bodyMd,
                fwz: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: context.eventColorOr(
                    (p) => p.textSecondary,
                    fwz: () => theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              )
              ?.copyWith(
                color: context.eventColorOr(
                  (p) => p.textSecondary,
                  fwz: () => theme.colorScheme.onSecondaryContainer,
                ),
              ),
        ),
        SizedBox(height: 28.h),
        CustomButton(
          text: l10n.giftViewMyTickets,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
