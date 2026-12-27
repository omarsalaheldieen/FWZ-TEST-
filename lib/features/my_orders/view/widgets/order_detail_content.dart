import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/data/models/order/order_model.dart';
import 'package:fwz/features/my_orders/model/order_detail_item_model.dart';
import 'package:fwz/features/my_orders/model/order_status_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Order detail body: number, details, ticket lines, discounts and the
/// payment breakdown with the total.
class OrderDetailContent extends StatelessWidget {
  final OrderDetailModel order;

  const OrderDetailContent({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final collapsed = OrderDetailItemModel.collapseItems(order.items);
    final hasDiscounts =
        order.hasTicketDiscount ||
        order.hasAccumulativeDiscount ||
        order.hasRedemptionDiscount;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16.w,
        20.h,
        16.w,
        32.h + AppSafeArea.bottomInset(context),
      ),
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OrderNumberTile(order: order, l10n: l10n),
          SizedBox(height: 16.h),
          _OrderDetailsPanel(order: order, l10n: l10n),
          SizedBox(height: 20.h),
          _GroupLabel(l10n.receiptTicketsCount(collapsed.length)),
          SizedBox(height: 8.h),
          for (final (i, item) in collapsed.indexed) ...[
            if (i > 0) SizedBox(height: 8.h),
            _OrderLine(model: item, currency: order.currency, l10n: l10n),
          ],
          if (hasDiscounts) ...[
            SizedBox(height: 20.h),
            _DiscountsPanel(order: order, l10n: l10n),
          ],
          SizedBox(height: 16.h),
          _BreakdownPanel(order: order, l10n: l10n),
        ],
      ),
    );
  }
}

/// "Order Date:" → "Order Date" (row keys sit in their own column).
String _key(String label) => label.replaceFirst(RegExp(r'\s*[:：]\s*$'), '');

/// Group panel: label on top, rows below, 12 apart.
class _Panel extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const _Panel({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: BorderRadius.circular(appPanelRadius(context).r),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => c.panelBorder,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GroupLabel(label),
          for (final child in children) ...[SizedBox(height: 12.h), child],
        ],
      ),
    );
  }
}

/// Key on the start side (muted), value on the end side (bold).
class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Row({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: context.eventText
                .or(
                  EventTextKind.bodyMd,
                  fwz: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    height: 1.4,
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => c.inkMuted,
                    ),
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.textSecondary,
                    fwz: () => c.inkMuted,
                  ),
                ),
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          value,
          textAlign: TextAlign.end,
          style: context.eventText
              .or(
                EventTextKind.labelLg,
                fwz: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color:
                      valueColor ??
                      context.eventColorOr(
                        (p) => p.textPrimary,
                        fwz: () => c.ink,
                      ),
                ),
              )
              ?.copyWith(
                color:
                    valueColor ??
                    context.eventColorOr(
                      (p) => p.textPrimary,
                      fwz: () => c.ink,
                    ),
              ),
        ),
      ],
    );
  }
}

class _OrderNumberTile extends StatelessWidget {
  final OrderDetailModel order;
  final AppLocalizations l10n;

  const _OrderNumberTile({required this.order, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.bgSurfaceRaised,
          fwz: () => c.tile,
        ),
        borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 16),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderSubtle,
            fwz: () => c.tileBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            l10n.receiptOrderNo,
            style: context.eventText
                .or(
                  EventTextKind.labelLg,
                  fwz: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: context.eventColorOr(
                      (p) => p.textPrimary,
                      fwz: () => c.ink,
                    ),
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => c.ink,
                  ),
                ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              '#${order.orderNumber}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText
                  .or(
                    EventTextKind.bodyMd,
                    fwz: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => c.inkMuted,
                      ),
                    ),
                  )
                  ?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => c.inkMuted,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderDetailsPanel extends StatelessWidget {
  final OrderDetailModel order;
  final AppLocalizations l10n;

  const _OrderDetailsPanel({required this.order, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final status = OrderStatusModel.text(context, order.status);
    final tx = order.latestTransaction;

    return _Panel(
      label: l10n.orderDetails,
      children: [
        _Row(
          label: _key(l10n.receiptOrderDate),
          value: order.formattedPlacedAt(l10n.localeName),
        ),
        _Row(
          label: _key(l10n.paymentStatus),
          value: status.label,
          valueColor: status.color,
        ),
        if (tx != null && tx.paymentMethodDisplay.isNotEmpty)
          _Row(
            label: _key(l10n.receiptPaymentMethod),
            value: tx.paymentMethodDisplay,
          ),
      ],
    );
  }
}

/// Tier chip: neutral pill, ticket glyph in the tier colour.
class _TierChip extends StatelessWidget {
  final String title;
  final String colorHex;

  const _TierChip({required this.title, required this.colorHex});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final glyph =
        parseHexColor(colorHex) ??
        context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.stateHover, fwz: () => c.chip),
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(PhosphorIconsFill.ticket, size: 12.r, color: glyph),
          SizedBox(width: 4.w),
          Text(
            title.toUpperCase(),
            style: context.eventText
                .or(
                  EventTextKind.badge,
                  fwz: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: isRtl ? 0 : 1,
                    height: 1.2,
                    color: context.eventColorOr(
                      (p) => p.textPrimary,
                      fwz: () => c.ink,
                    ),
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => c.ink,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

/// Tinted discount pill: info (ticket/accumulative) or success (code).
class _DiscountPill extends StatelessWidget {
  final String label;
  final Color tone;

  const _DiscountPill({required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.16),
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
      ),
      child: Text(
        label.toUpperCase(),
        style: context.eventText
            .or(
              EventTextKind.badge,
              fwz: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 10.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: isRtl ? 0 : 1,
                height: 1.2,
                color: tone,
              ),
            )
            ?.copyWith(color: tone),
      ),
    );
  }
}

/// One ticket line: tier, title, day, "qty × price" on the start side;
/// was / price / saved on the end side; discount pills below.
class _OrderLine extends StatelessWidget {
  final OrderDetailItemModel model;
  final String currency;
  final AppLocalizations l10n;

  const _OrderLine({
    required this.model,
    required this.currency,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final origTotal = model.originalTotalPrice(currency);
    final saved = model.savedAmount(currency, l10n);
    final detailItems = model.discountDetailItems(currency, l10n);
    final ticketDiscount = model.isRedemptionCodeDiscount
        ? null
        : model.discountLabel(l10n);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.bgSurfaceRaised,
          fwz: () => c.tile,
        ),
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 16),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderSubtle,
            fwz: () => c.tileBorder,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TierChip(
                      title: model.ticketTypeTitle,
                      colorHex: model.ticketTypeIconColor,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      model.ticketTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText
                          .or(
                            EventTextKind.labelLg,
                            fwz: theme.textTheme.titleSmall?.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                              color: context.eventColorOr(
                                (p) => p.textPrimary,
                                fwz: () => c.ink,
                              ),
                            ),
                          )
                          ?.copyWith(
                            color: context.eventColorOr(
                              (p) => p.textPrimary,
                              fwz: () => c.ink,
                            ),
                          ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      model.dayLabel(l10n.localeName),
                      style: context.eventText
                          .or(
                            EventTextKind.metaMedium,
                            fwz: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                              color: context.eventColorOr(
                                (p) => p.textSecondary,
                                fwz: () => c.inkMuted,
                              ),
                            ),
                          )
                          ?.copyWith(
                            color: context.eventColorOr(
                              (p) => p.textSecondary,
                              fwz: () => c.inkMuted,
                            ),
                          ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      model.unitPriceLine(currency).toUpperCase(),
                      style: context.eventText
                          .or(
                            EventTextKind.badge,
                            fwz: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: isRtl ? 0 : 1,
                              height: 1.3,
                              color: context.eventColorOr(
                                (p) => p.textPrimary,
                                fwz: () => c.ink,
                              ),
                            ),
                          )
                          ?.copyWith(
                            color: context.eventColorOr(
                              (p) => p.textPrimary,
                              fwz: () => c.ink,
                            ),
                          ),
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
                          .or(
                            EventTextKind.metaMedium,
                            fwz: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: context.eventColorOr(
                                (p) => p.textTertiary,
                                fwz: () => c.hint,
                              ),
                            ),
                          )
                          ?.copyWith(
                            color: context.eventColorOr(
                              (p) => p.textTertiary,
                              fwz: () => c.hint,
                            ),
                          ),
                    ),
                  Text(
                    model.totalPrice(currency),
                    style: context.eventText
                        .or(
                          EventTextKind.labelLg,
                          fwz: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: context.eventColorOr(
                              (p) => p.textPrimary,
                              fwz: () => c.ink,
                            ),
                          ),
                        )
                        ?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.textPrimary,
                            fwz: () => c.ink,
                          ),
                        ),
                  ),
                  if (saved != null)
                    Text(
                      saved,
                      style: context.eventText
                          .or(
                            EventTextKind.metaMedium,
                            fwz: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: context.eventColorOr(
                                (p) => p.statusSuccessFg,
                                fwz: () => c.success,
                              ),
                            ),
                          )
                          ?.copyWith(
                            color: context.eventColorOr(
                              (p) => p.statusSuccessFg,
                              fwz: () => c.success,
                            ),
                          ),
                    ),
                ],
              ),
            ],
          ),
          if (model.hasDiscount &&
              (ticketDiscount != null || detailItems.isNotEmpty)) ...[
            SizedBox(height: 8.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                if (ticketDiscount != null)
                  _DiscountPill(
                    label: ticketDiscount,
                    tone: context.eventColorOr(
                      (p) => p.statusInfoFg,
                      fwz: () => c.info,
                    ),
                  ),
                for (final entry in detailItems)
                  _DiscountPill(
                    label: entry.label,
                    tone: entry.isRedemption
                        ? context.eventColorOr(
                            (p) => p.statusSuccessFg,
                            fwz: () => c.success,
                          )
                        : context.eventColorOr(
                            (p) => p.statusInfoFg,
                            fwz: () => c.info,
                          ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DiscountsPanel extends StatelessWidget {
  final OrderDetailModel order;
  final AppLocalizations l10n;

  const _DiscountsPanel({required this.order, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final codes = order.redemptionCodes.map((e) => e.code).toList();
    final redeemedLabel = codes.isEmpty
        ? l10n.receiptRedeemed
        : '${l10n.receiptRedeemed} · ${codes.join(', ')}';

    return _Panel(
      label: l10n.orderDiscountsTitle,
      children: [
        if (order.hasTicketDiscount)
          _Row(
            label: l10n.cartTicketDiscountLabel,
            value: '− ${order.formattedTicketDiscount}',
            valueColor: context.eventColorOr(
              (p) => p.statusInfoFg,
              fwz: () => c.info,
            ),
          ),
        if (order.hasAccumulativeDiscount)
          _Row(
            label: l10n.cartDiscountLabel,
            value: '− ${order.formattedAccumulativeDiscount}',
            valueColor: context.eventColorOr(
              (p) => p.statusInfoFg,
              fwz: () => c.info,
            ),
          ),
        if (order.hasRedemptionDiscount)
          _Row(
            label: redeemedLabel,
            value: '− ${order.formattedRedemptionDiscount}',
            valueColor: context.eventColorOr(
              (p) => p.statusSuccessFg,
              fwz: () => c.success,
            ),
          ),
      ],
    );
  }
}

class _BreakdownPanel extends StatelessWidget {
  final OrderDetailModel order;
  final AppLocalizations l10n;

  const _BreakdownPanel({required this.order, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;

    return _Panel(
      label: l10n.receiptPaymentBreakdown,
      children: [
        _Row(
          label: l10n.receiptSubtotalTickets(order.items.length),
          value: order.formattedOriginalSubtotal,
        ),
        if (order.hasServiceFee)
          _Row(label: l10n.receiptServiceFee, value: order.formattedServiceFee),
        if (order.hasTicketDiscount)
          _Row(
            label: l10n.cartTicketDiscountLabel,
            value: '− ${order.formattedTicketDiscount}',
            valueColor: context.eventColorOr(
              (p) => p.statusInfoFg,
              fwz: () => c.info,
            ),
          ),
        if (order.hasAccumulativeDiscount)
          _Row(
            label: l10n.cartDiscountLabel,
            value: '− ${order.formattedAccumulativeDiscount}',
            valueColor: context.eventColorOr(
              (p) => p.statusInfoFg,
              fwz: () => c.info,
            ),
          ),
        if (order.hasRedemptionDiscount)
          _Row(
            label: l10n.receiptRedeemed,
            value: '− ${order.formattedRedemptionDiscount}',
            valueColor: context.eventColorOr(
              (p) => p.statusSuccessFg,
              fwz: () => c.success,
            ),
          ),
        // Credit from the owned ticket on a paid upgrade.
        if (order.hasOwnedUpgrade)
          _Row(
            label: l10n.cartOwnedTicketLabel,
            value: '− ${order.formattedOwnedUpgradeTotal}',
            valueColor: context.eventColorOr(
              (p) => p.statusDangerFg,
              fwz: () => c.danger,
            ),
          ),
        if (order.hasProcessingFee)
          _Row(
            label: l10n.receiptProcessingFee,
            value: order.formattedProcessingFee,
          ),
        Container(
          height: 1,
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => c.panelBorder,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                l10n.paymentTotalAmount.toUpperCase(),
                style: context.eventText
                    .or(
                      EventTextKind.titleMd,
                      fwz: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: context.eventColorOr(
                          (p) => p.textPrimary,
                          fwz: () => c.ink,
                        ),
                      ),
                    )
                    ?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textPrimary,
                        fwz: () => c.ink,
                      ),
                    ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              order.formattedTotal,
              style: context.eventText
                  .or(
                    EventTextKind.displayMd,
                    fwz: theme.textTheme.displaySmall?.copyWith(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: context.eventColorOr(
                        (p) => p.textAccent,
                        fwz: () => c.brand,
                      ),
                    ),
                  )
                  ?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textAccent,
                      fwz: () => c.brand,
                    ),
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Uppercase tracked group label.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      label.toUpperCase(),
      style: context.eventText
          .or(
            EventTextKind.buttonSm,
            fwz: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: isRtl ? 0 : 1.5,
              height: 1.3,
              color: context.eventColorOr(
                (p) => p.textTertiary,
                fwz: () => context.appColors.hint,
              ),
            ),
          )
          ?.copyWith(
            color: context.eventColorOr(
              (p) => p.textTertiary,
              fwz: () => context.appColors.hint,
            ),
          ),
    );
  }
}
