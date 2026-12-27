import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/cart/cart_api_model.dart';
import 'package:fwz/features/cart/view/widgets/cart_switch_payment_summary.dart';
import 'package:fwz/features/cart/view_model/cart_view_model.dart';
import 'package:fwz/features/my_tickets/view/widgets/confirm_switch_ticket_card.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Confirm sheet for a two-step redemption code (CONFIRM_* status): add or
/// switch in the cart, or upgrade an owned ticket (FROM/TO + payment).
class CartRedemptionConfirmSheet extends StatefulWidget {
  final ApplyRedemptionCodeResponse info;
  final CartViewModel vm;

  const CartRedemptionConfirmSheet._({required this.info, required this.vm});

  static Future<void> show(
    BuildContext context, {
    required ApplyRedemptionCodeResponse info,
    required CartViewModel vm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CartRedemptionConfirmSheet._(info: info, vm: vm),
    );
  }

  @override
  State<CartRedemptionConfirmSheet> createState() =>
      _CartRedemptionConfirmSheetState();
}

class _CartRedemptionConfirmSheetState
    extends State<CartRedemptionConfirmSheet> {
  bool _isLoading = false;
  String? _error;

  Future<void> _confirm() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    await widget.vm.confirmRedemptionCode(context);
    if (!mounted) return;
    if (widget.vm.redeemError != null) {
      setState(() {
        _isLoading = false;
        _error = widget.vm.redeemError;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  void _cancel() {
    widget.vm.clearPendingConfirm();
    Navigator.of(context).pop();
  }

  /// "{title} ({type})", or just the title. The type matters: both sides
  /// share the same event-day title, only the tier differs.
  String _label(String title, String? type) =>
      (type == null || type.isEmpty) ? title : '$title ($type)';

  String _title(AppLocalizations l10n) {
    if (widget.info.isConfirmReplaceCartTicket) {
      return l10n.cartRedemptionSwitchTitle;
    }
    if (widget.info.isConfirmReplaceOwnedTicket) {
      return l10n.cartRedemptionConfirmReplaceOwnedTitle;
    }
    return l10n.cartRedemptionConfirmAddTitle;
  }

  /// Whether the target is a higher tier than the cart ticket, by
  /// `originalPrice` (null when either price is missing).
  bool? _isTargetHigherTier() {
    final targetPrice = double.tryParse(
      widget.info.targetTicket?.originalPrice ?? '',
    );
    final currentPrice = double.tryParse(
      widget.info.currentCartTicket?.originalPrice ?? '',
    );
    if (targetPrice == null || currentPrice == null) return null;
    return targetPrice > currentPrice;
  }

  /// "{title} {type}" (no parentheses), for the switch body's wording.
  String _plainTierLabel(String title, String? type) =>
      (type == null || type.isEmpty) ? title : '$title $type';

  String _body(AppLocalizations l10n) {
    final target = _label(
      widget.info.targetTicket?.title ?? '',
      widget.info.targetTicket?.ticketType,
    );
    if (widget.info.isConfirmReplaceCartTicket) {
      // Higher/lower-tier wording by price; generic wording if unknown.
      final isHigher = _isTargetHigherTier();
      final targetPlain = widget.info.targetTicket?.title ?? '';
      final currentPlain = _plainTierLabel(
        widget.info.currentCartTicket?.title ?? '',
        widget.info.currentCartTicket?.ticketType,
      );
      if (isHigher == true) {
        return l10n.cartRedemptionSwitchHigherBody(targetPlain, currentPlain);
      }
      if (isHigher == false) {
        return l10n.cartRedemptionSwitchLowerBody(targetPlain, currentPlain);
      }
      final current = _label(
        widget.info.currentCartTicket?.title ?? '',
        widget.info.currentCartTicket?.ticketType,
      );
      return l10n.cartRedemptionConfirmReplaceCartBody(current, target);
    }
    if (widget.info.isConfirmReplaceOwnedTicket) {
      // The owned ticket is in ownedUpgradePreview (currentCartTicket is null
      // for this status).
      final current = _label(
        widget.info.ownedUpgradePreview?.sourceTicketTitle ??
            widget.info.currentCartTicket?.title ??
            '',
        widget.info.ownedUpgradePreview?.sourceTicketType ??
            widget.info.currentCartTicket?.ticketType,
      );
      return l10n.cartRedemptionConfirmReplaceOwnedBody(current, target);
    }
    return l10n.cartRedemptionConfirmAddBody(target);
  }

  // Date helpers for the FROM/TO cards

  static String _shortDate(String? date) {
    if (date == null || date.isEmpty) return '';
    final dt = DateTime.tryParse(date);
    if (dt == null) return date;
    return formatDateShort(dt);
  }

  static String _tierAndDate(String? type, String? date) {
    final d = _shortDate(date);
    if (type == null || type.isEmpty) return d;
    if (d.isEmpty) return type;
    return '$type - $d';
  }

  String get _currency => widget.info.cart.currency;

  /// Tier colour looked up by type title in TicketsProvider (null when not
  /// loaded or no match).
  Color? _tierColor(String? title) {
    if (title == null || title.isEmpty) return null;
    for (final t in TicketsProvider.instance.ticketTypes) {
      if (t.title.toLowerCase() == title.toLowerCase()) return t.color;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // At most 80% of the screen; overflow scrolls inside.
    final media = MediaQuery.of(context);
    final maxHeight = math.min(
      media.size.height * 0.80,
      media.size.height - media.padding.top - 16.h,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
        decoration: BoxDecoration(
          color: context.eventColors.bgCanvas,
          borderRadius: context.eventRadii.top(EventRadiusToken.xxxl),
        ),
        child: AppSafeArea(
          top: true,
          pinnedButton: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: context.eventColors.borderDefault,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 6.h),
              Flexible(
                child: SingleChildScrollView(
                  child: widget.info.isConfirmReplaceOwnedTicket
                      ? _UpgradeConfirmBody(
                          title: _title(l10n),
                          infoBannerText: _body(l10n),
                          error: _error,
                          isLoading: _isLoading,
                          onConfirm: _confirm,
                          onClose: _cancel,
                          currency: _currency,
                          fromTitle: _label(
                            widget
                                    .info
                                    .ownedUpgradePreview
                                    ?.sourceTicketTitle ??
                                widget.info.currentCartTicket?.title ??
                                '',
                            null,
                          ),
                          fromTierAndDate: _tierAndDate(
                            widget.info.ownedUpgradePreview?.sourceTicketType,
                            // The FROM ticket's own date, else the target's
                            widget
                                    .info
                                    .ownedUpgradePreview
                                    ?.sourceEventDayDate ??
                                widget.info.targetTicket?.eventDayDate,
                          ),
                          // API hex colour first, then the title lookup
                          fromTierColor:
                              parseHexColor(
                                widget
                                    .info
                                    .ownedUpgradePreview
                                    ?.sourceTicketIconColor,
                              ) ??
                              _tierColor(
                                widget
                                    .info
                                    .ownedUpgradePreview
                                    ?.sourceTicketType,
                              ),
                          fromPrice:
                              widget
                                  .info
                                  .ownedUpgradePreview
                                  ?.sourceOriginalPrice ??
                              '0',
                          toTitle: widget.info.targetTicket?.title ?? '',
                          toTierAndDate: _tierAndDate(
                            widget.info.targetTicket?.ticketType,
                            widget.info.targetTicket?.eventDayDate,
                          ),
                          // API hex colour first, then the title lookup
                          toTierColor:
                              parseHexColor(
                                widget.info.targetTicket?.iconColor,
                              ) ??
                              _tierColor(widget.info.targetTicket?.ticketType),
                          toPrice:
                              widget
                                  .info
                                  .ownedUpgradePreview
                                  ?.targetPriceAfterCode ??
                              widget.info.targetTicket?.priceAfterRedemption ??
                              '0',
                          // Pre-code price, struck through on the TO card
                          toOriginalPrice:
                              widget.info.targetTicket?.originalPrice,
                          // Code pill: the code the user typed (not echoed by
                          // the API) + the preview's discount
                          codeLabel: widget.vm.redemptionCode
                              .trim()
                              .toUpperCase(),
                          codeDiscountPercent: widget
                              .info
                              .ownedUpgradePreview
                              ?.discountPercentage,
                          // Payment Summary's "Redeem Code" row
                          redeemCodeAmount: widget
                              .info
                              .ownedUpgradePreview
                              ?.codeDiscountOnTarget,
                          difference:
                              widget.info.ownedUpgradePreview?.payable ?? '0',
                        )
                      : widget.info.isConfirmReplaceCartTicket
                      ? _SwitchTicketConfirmBody(
                          title: _title(l10n),
                          body: _body(l10n),
                          targetTicket: widget.info.targetTicket,
                          targetTierColor:
                              parseHexColor(
                                widget.info.targetTicket?.iconColor,
                              ) ??
                              _tierColor(widget.info.targetTicket?.ticketType),
                          currency: _currency,
                          error: _error,
                          isLoading: _isLoading,
                          onConfirm: _confirm,
                          onCancel: _cancel,
                          confirmLabel: l10n.cartRedemptionSwitchConfirmButton,
                          cancelLabel: l10n.cartRedemptionSwitchCancelButton,
                        )
                      : _AddOrReplaceCartConfirmBody(
                          title: _title(l10n),
                          body: _body(l10n),
                          targetTicket: widget.info.targetTicket,
                          // API hex colour first, then the title lookup
                          targetTierColor:
                              parseHexColor(
                                widget.info.targetTicket?.iconColor,
                              ) ??
                              _tierColor(widget.info.targetTicket?.ticketType),
                          currency: _currency,
                          error: _error,
                          isLoading: _isLoading,
                          onConfirm: _confirm,
                          onCancel: _cancel,
                          confirmLabel: l10n.cartRedemptionConfirmButton,
                          cancelLabel: l10n.dismiss,
                        ),
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}

/// CONFIRM_REPLACE_CART_TICKET: swap icon, title, tier-aware body, target
/// preview, Confirm + Cancel.
class _SwitchTicketConfirmBody extends StatelessWidget {
  final String title;
  final String body;
  final CartTargetTicketModel? targetTicket;
  final Color? targetTierColor;
  final String currency;
  final String? error;
  final bool isLoading;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final String confirmLabel;
  final String cancelLabel;

  const _SwitchTicketConfirmBody({
    required this.title,
    required this.body,
    required this.targetTicket,
    required this.targetTierColor,
    required this.currency,
    required this.error,
    required this.isLoading,
    required this.onConfirm,
    required this.onCancel,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final accent = context.eventColors.actionPrimaryBg;
    final mutedColor = context.eventColors.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96.r,
          height: 96.r,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.1),
            borderRadius: context.eventRadii.full,
          ),
          child: Center(
            child: PhosphorIcon(
              PhosphorIconsBold.arrowsClockwise,
              size: 48.r,
              color: accent,
            ),
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.displayMd)
              .copyWith(color: p.textPrimary),
        ),
        SizedBox(height: 8.h),
        Text(
          body,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.bodyMd)
              .copyWith(color: mutedColor),
        ),
        if (targetTicket != null) ...[
          SizedBox(height: 20.h),
          _TargetTicketPreviewCard(
            ticket: targetTicket!,
            tierColor: targetTierColor,
            currency: currency,
          ),
        ],
        if (error != null) ...[
          SizedBox(height: 12.h),
          Text(
            error!,
            textAlign: TextAlign.center,
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: context.eventColors.statusDangerFg),
          ),
        ],
        SizedBox(height: 24.h),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: confirmLabel,
                isLoading: isLoading,
                isEnabled: !isLoading,
                onPressed: onConfirm,
              ),
            ),
            SizedBox(width: 12.w),
            SizedBox(
              width: 100.w,
              height: 48.h,
              child: OutlinedButton(
                onPressed: isLoading ? null : onCancel,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: accent),
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.md,
                  ),
                ),
                child: Text(
                  cancelLabel,
                  style: context.eventText.style(EventTextKind.buttonMd),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// CONFIRM_ADD_TICKET: icon, title, body, target preview, Confirm + Cancel
/// (no FROM/TO or payment summary; nothing is paid yet).
class _AddOrReplaceCartConfirmBody extends StatelessWidget {
  final String title;
  final String body;
  final CartTargetTicketModel? targetTicket;

  /// Tier icon colour (null = muted).
  final Color? targetTierColor;
  final String currency;
  final String? error;
  final bool isLoading;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final String confirmLabel;
  final String cancelLabel;

  const _AddOrReplaceCartConfirmBody({
    required this.title,
    required this.body,
    required this.targetTicket,
    required this.targetTierColor,
    required this.currency,
    required this.error,
    required this.isLoading,
    required this.onConfirm,
    required this.onCancel,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final accent = p.actionPrimaryBg;
    final accentText = p.textAccent;
    final mutedColor = p.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 8.h),
        Container(
          width: 96.r,
          height: 96.r,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: context.eventRadii.full,
          ),
          child: Center(
            child: PhosphorIcon(
              PhosphorIconsRegular.ticket,
              size: 64.r,
              color: accentText,
            ),
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.titleLg)
              .copyWith(color: p.textPrimary),
        ),
        SizedBox(height: 8.h),
        Text(
          body,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.bodyMd)
              .copyWith(color: mutedColor),
        ),
        if (targetTicket != null) ...[
          SizedBox(height: 20.h),
          _TargetTicketPreviewCard(
            ticket: targetTicket!,
            tierColor: targetTierColor,
            currency: currency,
          ),
        ],
        if (error != null) ...[
          SizedBox(height: 12.h),
          Text(
            error!,
            textAlign: TextAlign.center,
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: context.eventColors.statusDangerFg),
          ),
        ],
        SizedBox(height: 24.h),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: confirmLabel,
                isLoading: isLoading,
                isEnabled: !isLoading,
                onPressed: onConfirm,
              ),
            ),
            SizedBox(width: 12.w),
            SizedBox(
              width: 100.w,
              height: 48.h,
              child: OutlinedButton(
                onPressed: isLoading ? null : onCancel,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: accent),
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.md,
                  ),
                ),
                child: Text(
                  cancelLabel,
                  style: context.eventText.style(EventTextKind.buttonMd),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// CONFIRM_REPLACE_OWNED_TICKET: info note, FROM → TO cards, payment
/// summary and one Confirm button.
class _UpgradeConfirmBody extends StatelessWidget {
  final String title;
  final String infoBannerText;
  final String? error;
  final bool isLoading;
  final VoidCallback onConfirm;
  final VoidCallback onClose;
  final String currency;
  final String fromTitle;
  final String fromTierAndDate;

  /// FROM/TO tier icon colours (null = primary).
  final Color? fromTierColor;
  final String fromPrice;
  final String toTitle;
  final String toTierAndDate;
  final Color? toTierColor;
  final String toPrice;

  /// Target's pre-code price (struck through); null if not sent.
  final String? toOriginalPrice;

  /// Code pill on the TO card (shown only when both are set).
  final String? codeLabel;
  final double? codeDiscountPercent;

  /// The code's discount on the target ("Redeem Code" summary row).
  final String? redeemCodeAmount;

  final String difference;

  const _UpgradeConfirmBody({
    required this.title,
    required this.infoBannerText,
    required this.error,
    required this.isLoading,
    required this.onConfirm,
    required this.onClose,
    required this.currency,
    required this.fromTitle,
    required this.fromTierAndDate,
    required this.fromTierColor,
    required this.fromPrice,
    required this.toTitle,
    required this.toTierAndDate,
    required this.toTierColor,
    required this.toPrice,
    this.toOriginalPrice,
    this.codeLabel,
    this.codeDiscountPercent,
    this.redeemCodeAmount,
    required this.difference,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final isFree = (double.tryParse(difference) ?? 0) <= 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: context.eventText
                    .style(EventTextKind.titleLg)
                    .copyWith(color: p.textPrimary),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        // Same recipe as the activation sheet's info note
        _InfoNote(text: infoBannerText),
        SizedBox(height: 16.h),
        ConfirmSwitchTicketCard(
          variant: ConfirmSwitchCardVariant.from,
          label: l10n.confirmSwitchFromLabel,
          pillText: l10n.confirmSwitchWillBeInvalid,
          title: fromTitle,
          tierAndDate: fromTierAndDate,
          tierColor: fromTierColor ?? context.eventColors.textAccent,
          priceDisplay: fromPrice,
          currency: currency,
        ),
        SizedBox(height: 10.h),
        SizedBox(
          height: 32.h,
          child: Center(
            child: PhosphorIcon(
              PhosphorIconsBold.arrowCircleDown,
              size: 28.r,
              color: context.eventColors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: 10.h),
        ConfirmSwitchTicketCard(
          variant: ConfirmSwitchCardVariant.to,
          label: l10n.confirmSwitchToLabel,
          pillText: l10n.confirmSwitchNewTicketBadge,
          title: toTitle,
          tierAndDate: toTierAndDate,
          tierColor: toTierColor ?? context.eventColors.textAccent,
          priceDisplay: toPrice,
          currency: currency,
          originalPriceDisplay: toOriginalPrice,
          codeLabel: codeLabel,
          codeDiscountPercent: codeDiscountPercent,
        ),
        SizedBox(height: 16.h),
        // Breakdown: new (pre-code) price − owned ticket − code = difference.
        CartSwitchPaymentSummary(
          newPrice: toOriginalPrice ?? toPrice,
          ownedTicketPrice: fromPrice,
          redeemCodeAmount: redeemCodeAmount ?? '0',
          difference: difference,
          currency: currency,
          isFree: isFree,
        ),
        if (error != null) ...[
          SizedBox(height: 16.h),
          Text(
            error!,
            textAlign: TextAlign.center,
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: context.eventColors.statusDangerFg),
          ),
        ],
        SizedBox(height: 20.h),
        CustomButton(
          text: l10n.cartRedemptionConfirmButton,
          isLoading: isLoading,
          isEnabled: !isLoading,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}

/// Static target-ticket preview (image, title, price, tier) in a
/// highlighted card.
class _TargetTicketPreviewCard extends StatelessWidget {
  final CartTargetTicketModel ticket;

  /// Tier icon colour (null = subText).
  final Color? tierColor;
  final String currency;

  const _TargetTicketPreviewCard({
    required this.ticket,
    required this.tierColor,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final subText = p.textSecondary;

    final original = ticket.originalPrice;
    final afterCode = ticket.priceAfterRedemption;
    final hasDiscount =
        original != null && afterCode != null && original != afterCode;
    final displayPrice = afterCode ?? original ?? '0';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: p.bgSurface,
        border: Border.all(color: p.borderFocus, width: 2),
        borderRadius: context.eventRadii.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: context.eventRadii.lg,
            child: AppNetworkImage(
              imageUrl: ticket.imageUrl,
              width: 50.r,
              height: 50.r,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        ticket.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.eventText.style(EventTextKind.labelLg),
                      ),
                    ),
                    Text(
                      '$currency $displayPrice',
                      style: context.eventText.style(EventTextKind.labelMd),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if ((ticket.ticketType ?? '').isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIconsFill.ticket,
                            size: 14.r,
                            color: tierColor ?? subText,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            ticket.ticketType!,
                            style: context.eventText
                                .style(EventTextKind.bodySm)
                                .copyWith(color: subText),
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),
                    if (hasDiscount)
                      Text(
                        '$currency $original',
                        style: context.eventText
                            .style(EventTextKind.bodySm)
                            .copyWith(
                              color: subText,
                              decoration: TextDecoration.lineThrough,
                            ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Copy of the activation sheet's file-private _InfoNote
class _InfoNote extends StatelessWidget {
  final String text;
  const _InfoNote({required this.text});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final cardBg = p.statusInfoBg;
    final borderColor = p.statusInfoBorder;
    final textColor = p.textPrimary;
    final iconBg = p.bgSecondarySubtle;
    final iconFg = p.statusInfoFg;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: borderColor),
        borderRadius: context.eventRadii.xl,
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.25),
            spreadRadius: 4,
            blurRadius: 1,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: context.eventRadii.md,
            ),
            alignment: Alignment.center,
            child: PhosphorIcon(
              PhosphorIconsBold.info,
              size: 22.r,
              color: iconFg,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: context.eventText
                  .style(EventTextKind.bodySmLoose)
                  .copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
