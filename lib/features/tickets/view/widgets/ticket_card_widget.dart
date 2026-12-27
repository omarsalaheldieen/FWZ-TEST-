import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/ticket_image_placeholder.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/model/tickets_feature_flags.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_detail_sheet.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_upgrade_launcher.dart';
import 'package:fwz/features/tickets/view/widgets/venue_details_sheet.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Horizontal ticket card: 100×100 image with badges, name, date, venue,
/// price and the action row.
class TicketCardWidget extends StatelessWidget {
  final TicketCard card;
  final TicketsViewModel vm;
  final bool isDark;
  final String tierName;

  const TicketCardWidget({
    super.key,
    required this.card,
    required this.vm,
    required this.isDark,
    required this.tierName,
  });

  String get _currency {
    final c = CartProvider.instance.cart.currency;
    return c.isNotEmpty ? c : 'EGP';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final t = context.eventColors;
    final borderColor = t.borderStrong;
    final cardBg = t.bgSurfaceRaised;

    final isSoldOut = card.isSoldOut;
    final isInactive = !card.isPurchasable && !isSoldOut;
    final isUnavailable = isSoldOut || isInactive;

    // Ownership beats the cart same-day lock; isDaySwapping keeps same-day
    // cards locked for the whole swap.
    final ownership = isUnavailable
        ? TicketOwnershipState.none
        : vm.ownershipStateForCard(card);
    final hasOwnership = ownership != TicketOwnershipState.none;

    final isDaySwapping = vm.isDaySwapInProgress(card.startDate);
    final isLockedBySameDay =
        !hasOwnership &&
        (isDaySwapping ||
            (!isUnavailable &&
                TicketsFeatureFlags.lockOtherTiersOnSameDayEnabled &&
                vm.quantityInCart(card.id) == 0 &&
                vm.hasOtherTicketAddedForSameDay(card)));
    final lockingTierName = isLockedBySameDay
        ? (vm.lockingTierNameForSameDay(card) ?? '')
        : '';

    return Stack(
      children: [
        // Card shell
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            border: Border.all(color: borderColor, width: 1),
            borderRadius: context.eventRadii.xl,
          ),
          clipBehavior: Clip.hardEdge,
          child: Padding(
            padding: EdgeInsets.all(8.r),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: 100×100 image
                SizedBox(
                  width: 100.r,
                  height: 100.r,
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: context.eventRadii.md,
                          child: _CardImage(
                            card: card,
                            isDark: isDark,
                            isLocked: isLockedBySameDay,
                          ),
                        ),
                      ),
                      // Same-day lock: scrim and lock icon; badges stay on top
                      if (isLockedBySameDay)
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: context.eventRadii.md,
                            child: Container(
                              color: t.bgSurfaceSunken.withValues(alpha: 0.5),
                              alignment: Alignment.center,
                              child: PhosphorIcon(
                                PhosphorIconsFill.lockSimple,
                                size: 26.r,
                                color: MediaColors.text,
                              ),
                            ),
                          ),
                        ),
                      if (!isUnavailable && card.isEarlyBird)
                        Positioned(
                          top: 6.h,
                          left: 6.w,
                          child: _EarlyBirdBadge(
                            label: card.discountBannerText?.isNotEmpty == true
                                ? card.discountBannerText!
                                : l10n.ticketsEarlyBird,
                          ),
                        ),
                      if (!isUnavailable && card.discountPercent != null)
                        Positioned(
                          bottom: 6.h,
                          left: 6.w,
                          child: _DiscountBadge(percent: card.discountPercent!),
                        ),
                    ],
                  ),
                ),

                SizedBox(width: 8.w),

                // Right: content (no Spacer: the column is unbounded)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        card.eventName,
                        style: context.eventText.style(EventTextKind.labelLg),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (card.date.isNotEmpty) ...[
                        SizedBox(height: 5.h),
                        _DateRow(date: card.date, isDark: isDark),
                      ],
                      if (card.venueName != null) ...[
                        SizedBox(height: 4.h),
                        _CardVenueRow(
                          venueName: card.venueName!,
                          venueMapLink: card.venueMapLink,
                          venueDescription: card.venueDescription,
                          venueRules: card.venueRules,
                          facilities: card.venueFacilities,
                          isDark: isDark,
                        ),
                      ],
                      if (!isUnavailable) ...[
                        SizedBox(height: 5.h),
                        _PriceRow(card: card, isDark: isDark),
                        if (isLockedBySameDay &&
                            lockingTierName.isNotEmpty) ...[
                          SizedBox(height: 5.h),
                          _DayBookedRow(
                            tierName: lockingTierName,
                            isDark: isDark,
                            l10n: l10n,
                          ),
                        ],
                        SizedBox(height: 8.h),
                        _ActionButtons(
                          quantity: vm.quantityInCart(card.id),
                          isAdding: vm.isTicketAdding(card.id),
                          isRemoving: vm.isTicketRemoving(card.id),
                          isSwapping: vm.isTicketSwapping(card.id),
                          isDark: isDark,
                          l10n: l10n,
                          isLockedBySameDay: isLockedBySameDay,
                          ownership: ownership,
                          isUpgradeQuoting: vm.isUpgradeQuoting(card.id),
                          // Shared launcher, also used by the detail sheet
                          onUpgrade: () => showTicketUpgradeFlow(
                            context,
                            card: card,
                            vm: vm,
                            currency: _currency,
                          ),
                          // Browsing is public; the cart needs an account.
                          onAdd: () => AuthGate.guard(
                            context,
                            () => vm.addTicketUnit(
                              card.id,
                              card: card,
                              tierName: tierName,
                              currency: _currency,
                            ),
                          ),
                          onRemove: () => vm.removeTicketUnit(
                            card.id,
                            card: card,
                            tierName: tierName,
                            currency: _currency,
                          ),
                          onSwap: () => AuthGate.guard(
                            context,
                            () => vm.swapTicketForSameDay(
                              card,
                              tierName: tierName,
                              currency: _currency,
                            ),
                          ),
                          onDetails: () {
                            vm.logTicketDetailOpened(card, tierName);
                            TicketDetailSheet.show(
                              context,
                              card: card,
                              vm: vm,
                              isDark: isDark,
                              tierName: tierName,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Sold-out / inactive overlay
        if (isUnavailable)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: context.eventRadii.xl,
              child: Container(
                color: t.bgSurfaceSunken.withValues(alpha: 0.55),
              ),
            ),
          ),

        // Status pill
        if (isUnavailable)
          Positioned(
            left: 8.r,
            top: 8.r,
            width: 100.r,
            height: 100.r,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: MediaColors.scrim72,
                  border: Border.all(
                    color: context.eventColors.statusDangerBorder,
                  ),
                  borderRadius: context.eventRadii.full,
                ),
                child: Text(
                  isSoldOut ? l10n.ticketsSoldOut : l10n.ticketsInactive,
                  style: context.eventText
                      .style(EventTextKind.badge)
                      .copyWith(color: context.eventColors.statusDangerFg),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Card logo (grayscaled and dimmed when locked); falls back to the ticket
/// placeholder.
class _CardImage extends StatelessWidget {
  final TicketCard card;
  final bool isDark;
  final bool isLocked;
  const _CardImage({
    required this.card,
    required this.isDark,
    this.isLocked = false,
  });

  /// grayscale(1) brightness(.75) as a single color matrix — luma weights
  /// scaled by 0.75. Matches the design's locked-card image filter.
  static const List<double> _lockedMatrix = <double>[
    0.1595, 0.5364, 0.0542, 0, 0, //
    0.1595, 0.5364, 0.0542, 0, 0, //
    0.1595, 0.5364, 0.0542, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    final image = AppNetworkImage(
      // Logo, not the cover image (TicketCard.logoUrl); null → errorWidget
      imageUrl: card.logoUrl,
      fit: BoxFit.cover,
      width: 100.r,
      height: 100.r,
      errorWidget: TicketImagePlaceholder(
        iconSize: 32.r,
        icon: PhosphorIconsRegular.ticket,
      ),
    );
    if (!isLocked) return image;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(_lockedMatrix),
      child: image,
    );
  }
}

/// Early-bird badge (the discount banner text or "Early Bird").
class _EarlyBirdBadge extends StatelessWidget {
  final String label;
  const _EarlyBirdBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: t.statusSuccessFg,
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsBold.lightning,
            size: 10.r,
            color: t.textOnStatus,
          ),
          SizedBox(width: 3.w),
          Flexible(
            child: Text(
              label,
              // Glyph text/on-brand, label text/inverse
              style: context.eventText
                  .style(EventTextKind.badge)
                  .copyWith(color: t.textOnStatus),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Blue "n% off" badge.
class _DiscountBadge extends StatelessWidget {
  final int percent;
  const _DiscountBadge({required this.percent});

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: t.actionSecondaryFg,
        borderRadius: context.eventRadii.full,
      ),
      child: Text(
        '$percent% off',
        style: context.eventText
            .style(EventTextKind.badge)
            .copyWith(color: t.textOnSecondary),
      ),
    );
  }
}

/// Calendar icon and date.
class _DateRow extends StatelessWidget {
  final String date;
  final bool isDark;
  const _DateRow({required this.date, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PhosphorIcon(
          PhosphorIconsBold.calendarCheck,
          size: 12.r,
          color: context.eventColors.actionPrimaryBg,
        ),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            date,
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: subText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Venue name (opens the map link) and an info icon for venue details.
class _CardVenueRow extends StatelessWidget {
  final String venueName;
  final String? venueMapLink;
  final String? venueDescription;
  final String? venueRules;
  final List<String> facilities;
  final bool isDark;

  const _CardVenueRow({
    required this.venueName,
    required this.venueMapLink,
    this.venueDescription,
    this.venueRules,
    this.facilities = const [],
    required this.isDark,
  });

  Future<void> _openMap() async {
    if (venueMapLink == null) return;
    final uri = Uri.tryParse(venueMapLink!);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  bool get _hasDetails =>
      (venueDescription?.trim().isNotEmpty ?? false) ||
      (venueRules?.trim().isNotEmpty ?? false) ||
      facilities.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;
    final isLink = venueMapLink != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PhosphorIcon(
          PhosphorIconsBold.mapPin,
          size: 12.r,
          color: context.eventColors.actionPrimaryBg,
        ),
        SizedBox(width: 4.w),
        Flexible(
          child: GestureDetector(
            onTap: isLink ? _openMap : null,
            child: Text(
              venueName,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(
                    color: subText,
                    decoration: isLink
                        ? TextDecoration.underline
                        : TextDecoration.none,
                    decorationColor: subText,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (_hasDetails) ...[
          SizedBox(width: 4.w),
          GestureDetector(
            onTap: () => VenueDetailsSheet.showFromCard(
              context,
              venueName: venueName,
              venueDescription: venueDescription,
              venueRules: venueRules,
              facilities: facilities,
            ),
            child: PhosphorIcon(
              PhosphorIconsBold.info,
              size: 12.r,
              color: context.eventColors.actionSecondaryFg,
            ),
          ),
        ],
      ],
    );
  }
}

/// Price ("Free" at 0) and the crossed-out original price.
class _PriceRow extends StatelessWidget {
  final TicketCard card;
  final bool isDark;
  const _PriceRow({required this.card, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          card.isFree ? l10n.priceFree : 'EGP ${card.displayPrice}',
          style: context.eventText
              .style(EventTextKind.labelLg)
              .copyWith(color: context.eventColors.textAccent),
        ),
        if (card.originalPrice != null) ...[
          SizedBox(width: 4.w),
          Text(
            card.isOriginalPriceFree
                ? l10n.priceFree
                : 'EGP ${card.displayOriginalPrice}',
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(
                  color: context.eventColors.textSecondary,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: context.eventColors.textSecondary,
                ),
          ),
        ],
      ],
    );
  }
}

/// View Details plus the state-driven main button.
class _ActionButtons extends StatelessWidget {
  final int quantity;
  final bool isAdding;
  final bool isRemoving;
  final bool isSwapping;
  final bool isDark;
  final AppLocalizations l10n;
  final bool isLockedBySameDay;
  final TicketOwnershipState ownership;
  final bool isUpgradeQuoting;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onSwap;
  final VoidCallback onUpgrade;
  final VoidCallback onDetails;

  const _ActionButtons({
    required this.quantity,
    required this.isAdding,
    required this.isRemoving,
    required this.isSwapping,
    required this.isDark,
    required this.l10n,
    this.isLockedBySameDay = false,
    this.ownership = TicketOwnershipState.none,
    this.isUpgradeQuoting = false,
    required this.onAdd,
    required this.onRemove,
    required this.onSwap,
    required this.onUpgrade,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    // Danger "remove" pairing (trash on a soft red tint)
    final pinkFg = context.eventColors.statusDangerFg;
    final pinkBg = context.eventColors.statusDangerBg;

    return Row(
      children: [
        Expanded(
          child: TicketOutlineButton(
            label: l10n.ticketsViewDetails,
            isDark: isDark,
            onTap: onDetails,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          // Priority: ownership, then in-flight Swap / Add / Remove (keeps the
          // spinner), then quantity.
          child: ownership == TicketOwnershipState.owned
              ? CustomButton(
                  text: l10n.ticketsOwned,
                  icon: PhosphorIconsBold.checkCircle,
                  iconLeading: true,
                  iconSize: 13,
                  iconGap: 4,
                  isEnabled: false,
                  onPressed: null,
                  height: 32,
                  padding: EdgeInsets.zero,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  loaderSize: 20,
                )
              : ownership == TicketOwnershipState.included
              // Included: the Add label, disabled (the day is already covered)
              ? CustomButton(
                  text: '+ ${l10n.ticketsAddToCart}',
                  isEnabled: false,
                  onPressed: null,
                  height: 32,
                  padding: EdgeInsets.zero,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  loaderSize: 20,
                )
              : ownership == TicketOwnershipState.upgrade
              ? CustomButton(
                  text: l10n.ticketsUpgrade,
                  icon: PhosphorIconsBold.arrowUp,
                  iconLeading: true,
                  iconSize: 13,
                  iconGap: 4,
                  // The quote runs on this button (see the launcher)
                  isLoading: isUpgradeQuoting,
                  onPressed: onUpgrade,
                  height: 32,
                  padding: EdgeInsets.zero,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  loaderSize: 20,
                )
              : isSwapping
              ? CustomButton(
                  text: l10n.ticketsSwap,
                  icon: PhosphorIconsBold.arrowsLeftRight,
                  iconLeading: true,
                  iconSize: 13,
                  iconGap: 4,
                  isLoading: true,
                  onPressed: onSwap,
                  height: 32,
                  padding: EdgeInsets.zero,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  loaderSize: 20,
                )
              : isAdding
              ? CustomButton(
                  text: '+ ${l10n.ticketsAddToCart}',
                  isLoading: true,
                  onPressed: onAdd,
                  height: 32,
                  padding: EdgeInsets.zero,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  loaderSize: 20,
                )
              : isRemoving && TicketsFeatureFlags.oneTicketPerDayEnabled
              ? CustomButton(
                  text: l10n.cartRedemptionRemoveButton,
                  isLoading: true,
                  onPressed: onRemove,
                  height: 32,
                  padding: EdgeInsets.zero,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  buttonColor: pinkBg,
                  textColor: pinkFg,
                  loaderColor: pinkFg,
                  borderColor: pinkFg,
                  loaderSize: 20,
                )
              : quantity == 0
              ? (isLockedBySameDay
                    ? CustomButton(
                        text: l10n.ticketsSwap,
                        icon: PhosphorIconsBold.arrowsLeftRight,
                        iconLeading: true,
                        iconSize: 13,
                        iconGap: 4,
                        onPressed: onSwap,
                        height: 32,
                        padding: EdgeInsets.zero,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        loaderSize: 20,
                      )
                    : CustomButton(
                        text: '+ ${l10n.ticketsAddToCart}',
                        onPressed: onAdd,
                        height: 32,
                        padding: EdgeInsets.zero,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        loaderSize: 20,
                      ))
              // One unit per card: a pink Remove button instead of the stepper
              : TicketsFeatureFlags.oneTicketPerDayEnabled
              ? CustomButton(
                  text: l10n.cartRedemptionRemoveButton,
                  onPressed: onRemove,
                  height: 32,
                  padding: EdgeInsets.zero,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  buttonColor: pinkBg,
                  textColor: pinkFg,
                  loaderColor: pinkFg,
                  borderColor: pinkFg,
                  loaderSize: 20,
                )
              : _Stepper(
                  quantity: quantity,
                  isAdding: isAdding,
                  isRemoving: isRemoving,
                  onAdd: onAdd,
                  onRemove: onRemove,
                ),
        ),
      ],
    );
  }
}

/// Lock icon and "Day booked · TIER in cart" under a locked card's price.
class _DayBookedRow extends StatelessWidget {
  final String tierName;
  final bool isDark;
  final AppLocalizations l10n;

  const _DayBookedRow({
    required this.tierName,
    required this.isDark,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;
    final accent = context.eventColors.statusDangerFg;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PhosphorIcon(PhosphorIconsFill.lockSimple, size: 12.r, color: accent),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            l10n.ticketsDayBookedTier(tierName),
            style: context.eventText
                .style(EventTextKind.badge)
                .copyWith(color: subText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// +/- quantity stepper (only when oneTicketPerDayEnabled is off).
class _Stepper extends StatelessWidget {
  final int quantity;
  final bool isAdding;
  final bool isRemoving;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _Stepper({
    required this.quantity,
    required this.isAdding,
    required this.isRemoving,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isBusy = isAdding || isRemoving;
    final isDelete = quantity == 1;

    return Container(
      height: 32.h,
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.md,
        border: Border.all(
          color: context.eventColors.borderDefault,
          width: 1.0,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            quantity.toString(),
            style: context.eventText.style(EventTextKind.labelLg),
          ),
          Positioned(
            left: 2.w,
            top: 2.h,
            bottom: 2.h,
            child: GestureDetector(
              onTap: isBusy ? null : onRemove,
              child: Container(
                width: 26.r,
                decoration: BoxDecoration(
                  color: context.eventColors.actionPrimaryBg.withValues(
                    alpha: 0.05,
                  ),
                  borderRadius: context.eventRadii.sm,
                ),
                alignment: Alignment.center,
                child: isBusy
                    ? SizedBox(
                        width: 10.r,
                        height: 10.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: isDelete
                              ? context.eventColors.statusDangerFg
                              : context.eventColors.actionPrimaryBg,
                        ),
                      )
                    : isDelete
                    ? PhosphorIcon(
                        PhosphorIconsBold.trash,
                        size: 13.r,
                        color: context.eventColors.statusDangerFg,
                      )
                    : PhosphorIcon(
                        PhosphorIconsBold.minus,
                        size: 13.r,
                        color: context.eventColors.actionPrimaryBg,
                      ),
              ),
            ),
          ),
          Positioned(
            right: 2.w,
            top: 2.h,
            bottom: 2.h,
            child: GestureDetector(
              onTap: isBusy ? null : onAdd,
              child: Container(
                width: 26.r,
                decoration: BoxDecoration(
                  color: context.eventColors.actionPrimaryBg,
                  borderRadius: context.eventRadii.sm,
                ),
                alignment: Alignment.center,
                child: isBusy
                    ? SizedBox(
                        width: 10.r,
                        height: 10.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: context.eventColors.textOnPrimary,
                        ),
                      )
                    : PhosphorIcon(
                        PhosphorIconsBold.plus,
                        size: 13.r,
                        color: context.eventColors.textOnPrimary,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact outlined button (View Details in the action row).
class TicketOutlineButton extends StatelessWidget {
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const TicketOutlineButton({
    super.key,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32.h,
        // state/focus-ring outline
        decoration: BoxDecoration(
          border: Border.all(color: context.eventColors.borderFocus),
          borderRadius: context.eventRadii.md,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: context.eventText.style(EventTextKind.metaMedium),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
