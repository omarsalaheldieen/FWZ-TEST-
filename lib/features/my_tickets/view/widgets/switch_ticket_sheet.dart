import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/pay_with_valu_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/common/sheets/complete_profile_sheet.dart';
import 'package:fwz/core/config/payment_feature_flags.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/ticket/ticket_switch_model.dart';
import 'package:fwz/features/my_tickets/model/switch_candidate_model.dart';
import 'package:fwz/features/my_tickets/view/widgets/confirm_switch_info_card.dart';
import 'package:fwz/features/my_tickets/view/widgets/confirm_switch_payment_summary.dart';
import 'package:fwz/features/my_tickets/view/widgets/confirm_switch_ticket_card.dart';
import 'package:fwz/features/my_tickets/view/widgets/switch_candidate_card.dart';
import 'package:fwz/features/my_tickets/view/widgets/switch_current_ticket_card.dart';
import 'package:fwz/features/my_tickets/view/widgets/ticket_sheet_header.dart';
import 'package:fwz/features/my_tickets/view_model/switch_ticket_view_model.dart';
import 'package:fwz/features/payment/model/payment_result_args.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Switch/upgrade sheet (same event day, same price or higher): choose a
/// target, confirm, pay if needed; a paid success opens the receipt page.
class SwitchTicketSheet extends StatelessWidget {
  final String sourceUserTicketId;
  final String sourceTicketId;
  final String eventId;
  final String eventDayId;
  final String sourceTitle;
  final String sourceTierName;
  final String sourceTierColorHex;
  final String sourceDateLabel;
  final double sourcePrice;
  final String currency;
  final TicketSwitchQuoteResponse? initialQuote;
  final SwitchCandidateModel? initialTargetCandidate;

  const SwitchTicketSheet._({
    required this.sourceUserTicketId,
    required this.sourceTicketId,
    required this.eventId,
    required this.eventDayId,
    required this.sourceTitle,
    required this.sourceTierName,
    required this.sourceTierColorHex,
    required this.sourceDateLabel,
    required this.sourcePrice,
    required this.currency,
    this.initialQuote,
    this.initialTargetCandidate,
  });

  /// True only after a completed switch; the caller then refreshes the list
  /// and closes the stale detail sheet.
  static Future<bool> show(
    BuildContext context, {
    required String sourceUserTicketId,
    required String sourceTicketId,
    required String eventId,
    required String eventDayId,
    required String sourceTitle,
    required String sourceTierName,
    required String sourceTierColorHex,
    required String sourceDateLabel,
    required double sourcePrice,
    required String currency,
    // Pre-quoted browse launch: pass both to open directly on confirm.
    TicketSwitchQuoteResponse? initialQuote,
    SwitchCandidateModel? initialTargetCandidate,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.none,
      useSafeArea: false,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => SwitchTicketSheet._(
        sourceUserTicketId: sourceUserTicketId,
        sourceTicketId: sourceTicketId,
        eventId: eventId,
        eventDayId: eventDayId,
        sourceTitle: sourceTitle,
        sourceTierName: sourceTierName,
        sourceTierColorHex: sourceTierColorHex,
        sourceDateLabel: sourceDateLabel,
        sourcePrice: sourcePrice,
        currency: currency,
        initialQuote: initialQuote,
        initialTargetCandidate: initialTargetCandidate,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SwitchTicketViewModel>(
      create: (_) => SwitchTicketViewModel(
        sourceUserTicketId: sourceUserTicketId,
        sourceTicketId: sourceTicketId,
        eventId: eventId,
        eventDayId: eventDayId,
        sourceTitle: sourceTitle,
        sourceTierName: sourceTierName,
        sourceTierColorHex: sourceTierColorHex,
        sourceDateLabel: sourceDateLabel,
        sourcePrice: sourcePrice,
        currency: currency,
        initialQuote: initialQuote,
        initialTargetCandidate: initialTargetCandidate,
      ),
      child: const _SwitchTicketBody(),
    );
  }
}

// Body: picks the step and owns the sheet chrome
class _SwitchTicketBody extends StatefulWidget {
  const _SwitchTicketBody();

  @override
  State<_SwitchTicketBody> createState() => _SwitchTicketBodyState();
}

class _SwitchTicketBodyState extends State<_SwitchTicketBody> {
  // Navigate to the receipt only once per successful switch.
  bool _navigatedToReceipt = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<SwitchTicketViewModel>();
      // A pre-quoted launch starts on confirm (no candidate list).
      if (vm.step == SwitchStep.chooseTarget) {
        vm.loadCandidates(context);
      }
    });
  }

  /// After a PAID switch, replaces the sheet with PaymentResultPage; free
  /// switches keep the in-sheet success step.
  void _maybeNavigateToReceipt(SwitchTicketViewModel vm) {
    if (_navigatedToReceipt) return;
    if (vm.step != SwitchStep.success) return;
    if (vm.orderId.isEmpty) return; // free switch — no order, no receipt
    _navigatedToReceipt = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // pushReplacement swaps the sheet's route (the top of the stack) for the
      // receipt; a later pop would close the receipt itself.
      context.pushReplacement(
        AppRoutes.paymentResult,
        extra: PaymentResultArgs(
          orderMerchantRef: vm.orderMerchantRef,
          orderId: vm.orderId,
          // success is only reached after the VM verified the payment.
          deepLinkIsSuccess: true,
          shouldVerify: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Keep the sheet's top edge below the status bar.
    final maxHeight = math.min(
      media.size.height * 0.93,
      media.size.height - media.padding.top - 16.h,
    );
    final bg = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => context.appColors.background,
    );
    final vm = context.watch<SwitchTicketViewModel>();
    final l10n = AppLocalizations.of(context)!;

    _maybeNavigateToReceipt(vm);

    // Quoting shows on the Continue button instead of the overlay.
    final isBusy = vm.isSubmitting || vm.isVerifying;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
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
          // Stack at the top so the busy overlay also covers the pinned footer.
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Flexible so short steps shrink to their content.
                  Flexible(
                    child: ListView(
                      // shrinkWrap sizes short steps to their content
                      // (still capped and scrollable).
                      shrinkWrap: true,
                      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 12.h),
                      children: [
                        switch (vm.step) {
                          SwitchStep.chooseTarget => const _ChooseTargetStep(),
                          SwitchStep.confirm => const _ConfirmStep(),
                          SwitchStep.verifying => _BusyStep(
                            message: l10n.switchResultVerifying,
                          ),
                          SwitchStep.success => const _SuccessStep(),
                          SwitchStep.fail => const _FailStep(),
                        },
                      ],
                    ),
                  ),
                  // Pinned footer, outside the list so it never scrolls away.
                  const _PinnedFooter(),
                ],
              ),
              // Busy overlay during submits (verifying has its own busy step).
              if (isBusy && vm.step != SwitchStep.verifying)
                Positioned.fill(
                  child: Container(
                    color: bg.withValues(alpha: 0.9),
                    alignment: Alignment.center,
                    child: const _BusySpinner(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Runs the name check (GET /me) before a PAID submit only; an incomplete
/// profile opens CompleteProfileSheet instead of paying.
Future<void> _confirmSwitchSubmit(
  BuildContext context,
  SwitchTicketViewModel vm, {
  bool payWithValu = false,
}) async {
  if (vm.quote!.price.requiresPayment) {
    final isProfileComplete = await vm.ensureProfileComplete();
    if (!context.mounted) return;
    if (!isProfileComplete) {
      await CompleteProfileSheet.show(context);
      return;
    }
  }
  if (!context.mounted) return;
  await vm.submit(context, payWithValu: payWithValu);
}

// Pinned footer: the active step's primary action
class _PinnedFooter extends StatelessWidget {
  const _PinnedFooter();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SwitchTicketViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // No button while verifying.
    if (vm.step == SwitchStep.verifying) return const SizedBox.shrink();

    final Widget button = switch (vm.step) {
      SwitchStep.chooseTarget => CustomButton(
        text: l10n.switchContinueButton,
        isEnabled: vm.canContinue,
        isLoading: vm.isQuoting,
        onPressed: () => vm.goToConfirm(context),
      ),
      SwitchStep.confirm => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomButton(
            text: vm.quote!.price.requiresPayment
                ? l10n.confirmSwitchButtonPay(
                    vm.quote!.price.currency,
                    vm.quote!.price.priceDifference,
                  )
                : l10n.confirmSwitchButtonFree,
            isLoading: vm.isSubmitting && !vm.isValuSubmitting,
            isEnabled: !vm.isValuSubmitting,
            onPressed: () => _confirmSwitchSubmit(context, vm),
          ),
          // Pay with Valu, only when payment is required and the switch
          // is on
          if (PaymentFeatureFlags.valuEnabled &&
              vm.quote!.price.requiresPayment) ...[
            SizedBox(height: 8.h),
            PayWithValuButton(
              isLoading: vm.isValuSubmitting,
              isDisabled: vm.isSubmitting && !vm.isValuSubmitting,
              onPressed: () =>
                  _confirmSwitchSubmit(context, vm, payWithValu: true),
            ),
          ],
        ],
      ),
      SwitchStep.success => CustomButton(
        text: l10n.switchResultViewTicket,
        onPressed: () => Navigator.of(context).pop(true),
      ),
      SwitchStep.fail => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomButton(
            text: l10n.switchResultTryAgain,
            onPressed: () => vm.canRetryVerifyOnly
                ? vm.retryVerify()
                : vm.retryFromConfirm(),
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
      SwitchStep.verifying =>
        const SizedBox.shrink(), // unreachable, guarded above
    };

    return Padding(
      // Small gaps; AppSafeArea owns the device inset.
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 8.h),
      child: button,
    );
  }
}

class _BusySpinner extends StatelessWidget {
  const _BusySpinner();

  @override
  Widget build(BuildContext context) {
    return FwzSpinner(size: 40.r);
  }
}

class _BusyStep extends StatelessWidget {
  final String message;
  const _BusyStep({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final primary = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => context.appColors.accent,
    );
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );

    // Same look as the checkout loading screen.
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72.r,
            height: 72.r,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.12),
              borderRadius: context.eventRadii.or(
                EventRadiusToken.full,
                fwz: 999,
              ),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.lockKey,
                size: 32.r,
                color: primary,
              ),
            ),
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: 28.r,
            height: 28.r,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: primary),
          ),
          SizedBox(height: 20.h),
          Text(
            message,
            style: context.eventText.or(
              EventTextKind.labelLg,
              fwz: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.paymentOpeningCheckoutSub,
            style: context.eventText
                .or(
                  EventTextKind.bodySm,
                  fwz: theme.textTheme.bodySmall?.copyWith(color: subText),
                )
                ?.copyWith(color: subText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Step 1: choose target
class _ChooseTargetStep extends StatelessWidget {
  const _ChooseTargetStep();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<SwitchTicketViewModel>();
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TicketSheetHeader(
          title: l10n.switchPageTitle,
          onClose: () => Navigator.of(context).pop(false),
        ),
        SizedBox(height: 20.h),
        SwitchCurrentTicketCard(
          title: vm.sourceTitle,
          priceDisplay: vm.sourcePriceDisplay,
          currency: vm.currency,
          tierAndDate: vm.sourceTierAndDate,
          tierColor: vm.sourceTierColor,
        ),
        SizedBox(height: 20.h),
        Text(
          l10n.switchAvailableTicketsLabel,
          style: context.eventText
              .or(
                EventTextKind.bodyLg,
                fwz: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                  color: subText,
                ),
              )
              ?.copyWith(
                color: context.eventColorOr(
                  (p) => p.textPrimary,
                  fwz: () => subText,
                ),
              ),
        ),
        SizedBox(height: 2.h),
        Text(
          l10n.switchAvailableTicketsSubtitle,
          style: context.eventText
              .or(
                EventTextKind.bodySm,
                fwz: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 10.sp,
                  color: subText,
                ),
              )
              ?.copyWith(color: subText),
        ),
        SizedBox(height: 12.h),
        if (vm.isLoadingCandidates)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 40.h),
            child: const Center(child: CircularProgressIndicator()),
          )
        else if (vm.candidatesError != null)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Column(
              children: [
                Text(
                  vm.candidatesError!,
                  textAlign: TextAlign.center,
                  style: context.eventText
                      .or(
                        EventTextKind.bodyMd,
                        fwz: theme.textTheme.bodyMedium?.copyWith(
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
                SizedBox(height: 12.h),
                OutlinedButton(
                  onPressed: () => vm.loadCandidates(context),
                  child: Text(l10n.devicesRetry),
                ),
              ],
            ),
          )
        else if (vm.candidates.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Column(
              children: [
                Text(
                  l10n.switchEmptyTitle,
                  style: context.eventText.or(
                    EventTextKind.labelLg,
                    fwz: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 6.h),
                Text(
                  l10n.switchEmptySubtitle,
                  style: context.eventText
                      .or(
                        EventTextKind.bodySm,
                        fwz: theme.textTheme.bodySmall?.copyWith(
                          color: subText,
                        ),
                      )
                      ?.copyWith(color: subText),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else ...[
          for (final c in vm.candidates.where((c) => c.isSelectable)) ...[
            SwitchCandidateCard(
              candidate: c,
              isSelected: vm.selectedTicketId == c.ticketId,
              onTap: () => vm.selectCandidate(c.ticketId),
            ),
            SizedBox(height: 12.h),
          ],
          if (vm.candidates.any((c) => !c.isSelectable)) ...[
            Text(
              l10n.switchIneligibleLowerPrice,
              style: context.eventText
                  .or(
                    EventTextKind.bodyMd,
                    fwz: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      color: subText,
                    ),
                  )
                  ?.copyWith(color: subText),
            ),
            SizedBox(height: 12.h),
            for (final c in vm.candidates.where((c) => !c.isSelectable)) ...[
              SwitchCandidateCard(candidate: c, isSelected: false),
              SizedBox(height: 12.h),
            ],
          ],
        ],
        if (vm.quoteError != null) ...[
          SizedBox(height: 8.h),
          Text(
            vm.quoteError!,
            textAlign: TextAlign.center,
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
      ],
    );
  }
}

// Step 2: confirm
class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<SwitchTicketViewModel>();
    final quote = vm.quote!;
    final requiresPayment = quote.price.requiresPayment;
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TicketSheetHeader(
          title: l10n.confirmSwitchTitle,
          // No back arrow when the flow started on confirm.
          onBack: vm.skippedChooseTarget ? null : vm.backToChooseTarget,
          onClose: () => Navigator.of(context).pop(false),
        ),
        SizedBox(height: 20.h),
        Text(
          l10n.confirmSwitchReviewLabel,
          style: context.eventText
              .or(
                EventTextKind.bodySm,
                fwz: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                  color: subText,
                ),
              )
              ?.copyWith(color: subText),
        ),
        SizedBox(height: 10.h),
        ConfirmSwitchTicketCard(
          variant: ConfirmSwitchCardVariant.from,
          label: l10n.confirmSwitchFromLabel,
          pillText: l10n.confirmSwitchWillBeInvalid,
          title: quote.sourceTicket.name,
          tierAndDate: vm.sourceTierAndDate,
          tierColor: vm.sourceTierColor,
          priceDisplay: quote.price.sourceOriginalPrice,
          currency: quote.price.currency,
        ),
        SizedBox(height: 10.h),

        SizedBox(
          height: 32.h,
          child: Center(
            child: PhosphorIcon(
              PhosphorIconsBold.arrowCircleDown,
              size: 28.r,
              color: context.eventColorOr(
                (p) => p.textPrimary,
                fwz: () => theme.colorScheme.onPrimary,
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),

        ConfirmSwitchTicketCard(
          variant: ConfirmSwitchCardVariant.to,
          label: l10n.confirmSwitchToLabel,
          pillText: l10n.confirmSwitchNewTicketBadge,
          title: quote.targetTicket.name,
          tierAndDate: vm.targetTierAndDate,
          tierColor: vm.targetTierColor,
          priceDisplay: quote.price.targetTicketPrice,
          currency: quote.price.currency,
        ),
        SizedBox(height: 16.h),
        ConfirmSwitchPaymentSummary(
          originalPrice: quote.price.sourceOriginalPrice,
          newPrice: quote.price.targetTicketPrice,
          difference: quote.price.priceDifference,
          currency: quote.price.currency,
          isFree: !requiresPayment,
        ),
        SizedBox(height: 16.h),
        ConfirmSwitchInfoCard(includePaymentFailBullet: requiresPayment),
        if (vm.submitError != null) ...[
          SizedBox(height: 16.h),
          Text(
            vm.submitError!,
            textAlign: TextAlign.center,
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
      ],
    );
  }
}

// Step 3: success
class _SuccessStep extends StatelessWidget {
  const _SuccessStep();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<SwitchTicketViewModel>();
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );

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
          l10n.switchResultSuccessTitle,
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
          l10n.switchResultSuccessSubtitle,
          textAlign: TextAlign.center,
          style: context.eventText
              .or(
                EventTextKind.bodyMd,
                fwz: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: subText,
                ),
              )
              ?.copyWith(color: subText),
        ),
        if (vm.displayTicketTitle.isNotEmpty) ...[
          SizedBox(height: 16.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: context
                  .eventColorOr(
                    (p) => p.statusSuccessFg,
                    fwz: () => context.appColors.success,
                  )
                  .withValues(alpha: 0.14),
              borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
              border: Border.all(
                color: context
                    .eventColorOr(
                      (p) => p.statusSuccessFg,
                      fwz: () => context.appColors.success,
                    )
                    .withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.displayTicketTitle,
                  style: context.eventText.or(
                    EventTextKind.labelLg,
                    fwz: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
                if (vm.displayTierName.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    vm.displayTierName,
                    style: context.eventText
                        .or(
                          EventTextKind.bodySm,
                          fwz: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            color: subText,
                          ),
                        )
                        ?.copyWith(color: subText),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// Step 4: fail
class _FailStep extends StatelessWidget {
  const _FailStep();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<SwitchTicketViewModel>();
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );
    final message =
        vm.submitError ?? vm.verifyError ?? l10n.switchResultFailSubtitle;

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
                  (p) => p.statusDangerFg,
                  fwz: () => theme.colorScheme.error,
                )
                .withValues(alpha: 0.1),
            borderRadius: context.eventRadii.or(
              EventRadiusToken.full,
              fwz: 999,
            ),
          ),
          child: Icon(
            PhosphorIconsBold.xCircle,
            color: context.eventColorOr(
              (p) => p.statusDangerFg,
              fwz: () => theme.colorScheme.error,
            ),
            size: 48.r,
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          l10n.switchResultFailTitle,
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
          message,
          textAlign: TextAlign.center,
          style: context.eventText
              .or(
                EventTextKind.bodyMd,
                fwz: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: subText,
                ),
              )
              ?.copyWith(color: subText),
        ),
      ],
    );
  }
}
