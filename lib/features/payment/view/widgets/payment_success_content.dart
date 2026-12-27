import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/features/my_tickets/model/my_tickets_args.dart';
import 'package:fwz/features/my_tickets/view_model/my_tickets_view_model.dart';
import 'package:fwz/features/payment/model/payment_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Payment success receipt: hero, order details, collapsed ticket rows with
/// discount badges, breakdown and total.
class PaymentSuccessContent extends StatelessWidget {
  final PaymentReceiptModel receipt;

  const PaymentSuccessContent({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final collapsed = _collapseItems(receipt.items);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(5.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: _SuccessHero()),
                SizedBox(height: 20.h),
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    borderRadius: context.eventRadii.or(
                      EventRadiusToken.xl,
                      fwz: 12,
                    ),
                    border: Border.all(
                      color: context.eventColorOr(
                        (p) => p.borderDefault,
                        fwz: () => Theme.of(context).colorScheme.outline,
                      ),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeaderCard(receipt: receipt),
                      SizedBox(height: 12.h),
                      _SectionLabel(label: l10n.receiptTransactionDetails),
                      SizedBox(height: 8.h),
                      _OrderDetailsCard(receipt: receipt, l10n: l10n),
                      SizedBox(height: 12.h),
                      _SectionLabel(
                        label: l10n.receiptTicketsCount(collapsed.length),
                      ),
                      SizedBox(height: 8.h),
                      _TicketsList(items: collapsed, l10n: l10n),
                      SizedBox(height: 12.h),
                      _SectionLabel(label: l10n.receiptPaymentBreakdown),
                      SizedBox(height: 8.h),
                      _PaymentBreakdownCard(receipt: receipt, l10n: l10n),
                      SizedBox(height: 16.h),
                      _TotalAmountBar(receipt: receipt),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          _ViewTicketsButton(l10n: l10n),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  List<_CollapsedItem> _collapseItems(List<PaymentReceiptItem> items) {
    final map = <String, _CollapsedItem>{};
    for (final item in items) {
      final key = item.purchasableId;
      if (map.containsKey(key)) {
        map[key] = map[key]!.copyWithQty(map[key]!.qty + 1);
      } else {
        map[key] = _CollapsedItem(item: item, qty: 1);
      }
    }
    return map.values.toList();
  }
}

/// Receipt items grouped by purchasable id. Paid upgrades price from
/// newTicketPrice minus stacked discounts, like OrderDetailItemModel.
class _CollapsedItem {
  final PaymentReceiptItem item;
  final int qty;

  const _CollapsedItem({required this.item, required this.qty});

  _CollapsedItem copyWithQty(int q) => _CollapsedItem(item: item, qty: q);

  /// Face value: newTicketPrice for a paid upgrade, else originalUnitPrice.
  double get _displayOriginalValue => item.ticketSwitch?.isPaidUpgrade == true
      ? item.ticketSwitch!.newTicketPriceValue
      : (double.tryParse(item.originalUnitPrice) ?? 0);

  /// After stacked per-item discounts (e.g. a code); a paid upgrade's
  /// unitPrice is only the price difference, so it isn't used.
  double get _displayEffectiveValue {
    if (item.ticketSwitch?.isPaidUpgrade == true) {
      final discount = double.tryParse(item.itemDiscountAmount) ?? 0;
      return item.ticketSwitch!.newTicketPriceValue - discount;
    }
    return double.tryParse(item.unitPrice) ?? 0;
  }

  String get unitPriceLine {
    final d = _displayOriginalValue;
    final p = '${item.currency} ${formatAmount(d)}';
    return qty > 1 ? '$qty × $p' : p;
  }

  String get totalPrice {
    final t = _displayEffectiveValue * qty;
    final fmt = formatAmount(t);
    return '${item.currency} $fmt';
  }

  String? get originalTotalPrice {
    if (_displayOriginalValue == _displayEffectiveValue) return null;
    final t = _displayOriginalValue * qty;
    final fmt = formatAmount(t);
    return '${item.currency} $fmt';
  }

  String? savedAmount(AppLocalizations l10n) {
    final d = double.tryParse(item.itemDiscountAmount) ?? 0;
    if (d <= 0) return null;
    final t = d * qty;
    final fmt = formatAmount(t);
    return l10n.receiptSavedAmount('${item.currency} $fmt');
  }

  bool get isRedemptionCodeDiscount => item.isRedemptionCodeDiscount;
  String? discountLabel(AppLocalizations l10n) => item.discountLabel(l10n);
  List<({String label, bool isRedemption})> discountDetailItems(
    AppLocalizations l10n,
  ) => item.discountDetailItems(qty, l10n);
}

/// Success icon, title and subtitle.
class _SuccessHero extends StatelessWidget {
  const _SuccessHero();

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final subText = p.textSecondary;

    return Column(
      children: [
        SvgPicture.asset(
          'assets/images/Icons/success.svg',
          width: 90.r,
          height: 90.r,
        ),
        SizedBox(height: 12.h),
        Text(
          l10n.paymentSuccessTitle,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.displayMd)
              .copyWith(color: p.textPrimary),
        ),
        SizedBox(height: 8.h),
        Text(
          l10n.paymentSuccessSubtitle,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.bodyMd)
              .copyWith(color: subText),
        ),
      ],
    );
  }
}

/// Muted section heading.
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: context.eventText
          .style(EventTextKind.bodyLgMedium)
          .copyWith(
            color: context.eventColorOr(
              (p) => p.textSecondary,
              fwz: () => Theme.of(context).colorScheme.onSecondaryContainer,
            ),
          ),
    );
  }
}

/// "Order No." header card.
class _HeaderCard extends StatelessWidget {
  final PaymentReceiptModel receipt;
  const _HeaderCard({required this.receipt});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.receiptOrderNo,
            style: context.eventText
                .style(EventTextKind.labelLg)
                .copyWith(color: p.textPrimary),
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Text(
              '#${receipt.orderNumber}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: p.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Order date, payment status and payment method.
class _OrderDetailsCard extends StatelessWidget {
  final PaymentReceiptModel receipt;
  final AppLocalizations l10n;
  const _OrderDetailsCard({required this.receipt, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(height: 1.6),
              children: [
                TextSpan(
                  text: '${l10n.receiptOrderDate} ',
                  style: context.eventText
                      .style(EventTextKind.labelLg)
                      .copyWith(color: p.textPrimary),
                ),
                TextSpan(
                  text: receipt.formattedPaidAt(l10n.localeName),
                  style: context.eventText
                      .style(EventTextKind.bodyLg)
                      .copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.paymentStatus} ',
                  style: context.eventText
                      .style(EventTextKind.labelLg)
                      .copyWith(color: p.textPrimary),
                ),
                TextSpan(
                  text: receipt.paymentStatus,
                  style: context.eventText
                      .style(EventTextKind.titleMd)
                      .copyWith(color: p.statusSuccessFg),
                ),
              ],
            ),
          ),
          if (receipt.paymentMethod.isNotEmpty) ...[
            SizedBox(height: 10.h),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.receiptPaymentMethod} ',
                    style: context.eventText
                        .style(EventTextKind.labelLg)
                        .copyWith(color: p.textPrimary),
                  ),
                  TextSpan(
                    text: receipt.paymentMethod,
                    style: context.eventText
                        .style(EventTextKind.bodyLg)
                        .copyWith(color: p.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Ticket-type chip with a tinted ticket icon.
class _TicketTypeChip extends StatelessWidget {
  final String title;
  final String colorHex;

  const _TicketTypeChip({required this.title, required this.colorHex});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final color = parseHexColor(colorHex) ?? p.statusWarningFg;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: p.bgSurfaceRaised,
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(PhosphorIconsFill.ticket, size: 12.r, color: color),
          SizedBox(width: 4.w),
          Text(
            title,
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: p.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Collapsed ticket rows.
class _TicketsList extends StatelessWidget {
  final List<_CollapsedItem> items;
  final AppLocalizations l10n;

  const _TicketsList({required this.items, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.indexed.map(((int, _CollapsedItem) e) {
        final (i, ci) = e;
        return Padding(
          padding: EdgeInsets.only(bottom: i < items.length - 1 ? 8.h : 0),
          child: _TicketRow(ci: ci, l10n: l10n),
        );
      }).toList(),
    );
  }
}

/// One ticket row. Badges as in order detail: TICKET_DISCOUNT gets a blue %
/// pill; accumulative (blue) and code (green) badges span the card width.
class _TicketRow extends StatelessWidget {
  final _CollapsedItem ci;
  final AppLocalizations l10n;

  const _TicketRow({required this.ci, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final subText = p.textSecondary;
    final hasDiscount = (double.tryParse(ci.item.itemDiscountAmount) ?? 0) > 0;
    final origTotal = ci.originalTotalPrice;
    final saved = ci.savedAmount(l10n);
    final detailItems = ci.discountDetailItems(l10n);

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info (left) + prices (right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TicketTypeChip(
                      title: ci.item.ticketTypeTitle,
                      colorHex: ci.item.ticketTypeIconColor,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      ci.item.ticketTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText
                          .style(EventTextKind.labelLg)
                          .copyWith(color: p.textPrimary),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      ci.item.dayLabel(l10n.localeName),
                      style: context.eventText
                          .style(EventTextKind.bodySm)
                          .copyWith(color: subText),
                    ),
                    Text(
                      ci.unitPriceLine,
                      style: context.eventText
                          .style(EventTextKind.labelMd)
                          .copyWith(color: subText),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (origTotal != null)
                    Text(
                      origTotal,
                      style: context.eventText
                          .style(EventTextKind.bodySm)
                          .copyWith(
                            color: subText,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: subText,
                          ),
                    ),
                  Text(
                    ci.totalPrice,
                    style: context.eventText
                        .style(EventTextKind.labelLg)
                        .copyWith(color: p.textPrimary),
                  ),
                  if (saved != null)
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.full,
                          fwz: 5,
                        ),
                        color: p.statusSuccessBg,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: Text(
                          saved,
                          style: context.eventText
                              .style(EventTextKind.bodySm)
                              .copyWith(color: p.statusSuccessFg),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Discount badges: full card width
          if (hasDiscount) ...[
            SizedBox(height: 8.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Blue pill: TICKET_DISCOUNT only
                  if (!ci.isRedemptionCodeDiscount &&
                      ci.discountLabel(l10n) != null) ...[
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: p.actionSecondaryFg,
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.full,
                          fwz: 999,
                        ),
                      ),
                      child: Text(
                        ci.discountLabel(l10n)!,
                        style: context.eventText
                            .style(EventTextKind.badge)
                            .copyWith(color: p.textOnSecondary),
                      ),
                    ),
                    SizedBox(width: 6.w),
                  ],
                  // Accumulative (blue) / Redemption (green) badges
                  ...detailItems.asMap().entries.map((e) {
                    final i = e.key;
                    final entry = e.value;
                    final isGreen = entry.isRedemption;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: context.eventRadii.or(
                              EventRadiusToken.full,
                              fwz: 999,
                            ),
                            border: Border.all(
                              color: isGreen
                                  ? p.statusSuccessBorder
                                  : p.statusInfoBorder,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            entry.label,
                            style: context.eventText
                                .style(EventTextKind.badge)
                                .copyWith(
                                  color: isGreen
                                      ? p.statusSuccessFg
                                      : p.statusInfoFg,
                                ),
                          ),
                        ),
                        if (i < detailItems.length - 1) SizedBox(width: 6.w),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Payment breakdown with per-source discount rows, as in order detail.
class _PaymentBreakdownCard extends StatelessWidget {
  final PaymentReceiptModel receipt;
  final AppLocalizations l10n;

  const _PaymentBreakdownCard({required this.receipt, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
      child: Column(
        children: [
          _BLine(
            label: l10n.receiptSubtotalTickets(receipt.items.length),
            value: receipt.formattedOriginalSubtotal,
          ),
          if (receipt.hasServiceFee) ...[
            SizedBox(height: 10.h),
            _BLine(
              label: l10n.receiptServiceFee,
              value: receipt.formattedServiceFee,
            ),
          ],
          if (receipt.hasTicketDiscount) ...[
            SizedBox(height: 10.h),
            _BLine(
              label: l10n.cartTicketDiscountLabel,
              value: '- ${receipt.formattedTicketDiscount}',
              valueColor: p.statusInfoFg,
            ),
          ],
          if (receipt.hasAccumulativeDiscount) ...[
            SizedBox(height: 10.h),
            _BLine(
              label: l10n.cartDiscountLabel,
              value: '- ${receipt.formattedAccumulativeDiscount}',
              valueColor: p.statusInfoFg,
            ),
          ],
          if (receipt.hasRedemptionDiscount) ...[
            SizedBox(height: 10.h),
            _BLine(
              label: l10n.receiptRedeemed,
              value: '- ${receipt.formattedRedemptionDiscount}',
              valueColor: p.statusSuccessFg,
            ),
          ],
          // Owned-ticket credit toward an upgrade, styled like the cart's
          if (receipt.hasOwnedUpgrade) ...[
            SizedBox(height: 10.h),
            _BLine(
              label: l10n.cartOwnedTicketLabel,
              value: '- ${receipt.formattedOwnedUpgradeTotal}',
              valueColor: p.statusDangerFg,
            ),
          ],
          if (receipt.hasProcessingFee) ...[
            SizedBox(height: 10.h),
            _BLine(
              label: l10n.receiptProcessingFee,
              value: receipt.formattedProcessingFee,
            ),
          ],
        ],
      ),
    );
  }
}

class _BLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _BLine({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final labelColor = p.textSecondary;
    final valColor = valueColor ?? p.textSecondary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.eventText
              .style(EventTextKind.bodyMd)
              .copyWith(color: labelColor),
        ),
        Text(
          value,
          style: context.eventText
              .style(EventTextKind.labelLg)
              .copyWith(color: valColor),
        ),
      ],
    );
  }
}

/// "Total amount" bar.
class _TotalAmountBar extends StatelessWidget {
  final PaymentReceiptModel receipt;

  const _TotalAmountBar({required this.receipt});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: p.borderStrong, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            l10n.paymentTotalAmount,
            style: context.eventText
                .style(EventTextKind.titleMd)
                .copyWith(color: p.textPrimary),
          ),
          SizedBox(width: 6.w),
          Text(
            receipt.formattedTotal,
            style: context.eventText
                .style(EventTextKind.displaySm)
                .copyWith(color: p.textAccent),
          ),
        ],
      ),
    );
  }
}

/// Opens My Tickets on the Active tab.
class _ViewTicketsButton extends StatelessWidget {
  final AppLocalizations l10n;
  const _ViewTicketsButton({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: OutlinedButton(
        onPressed: () {
          context.push(
            AppRoutes.myTickets,
            extra: const MyTicketsArgs(initialTab: MyTicketsTab.active),
          );
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: p.actionPrimaryBg,
          side: BorderSide(color: p.actionPrimaryBorder),
          shape: RoundedRectangleBorder(
            borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 14),
          ),
        ),
        child: Text(
          l10n.paymentViewMyTickets,
          style: context.eventText
              .style(EventTextKind.buttonLg)
              .copyWith(color: p.textOnPrimary),
        ),
      ),
    );
  }
}
