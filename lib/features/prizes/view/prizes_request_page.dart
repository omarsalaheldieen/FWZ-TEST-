import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/prizes/view/widgets/prize_selection_invalid_sheet.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_invalid_items_alert.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/features/prizes/view/widgets/redemption_line_row.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Draft basket at /prizes/request (pushed from the "N Added" pill). Confirm
/// posts the reservation and pops; the tab then shows the confirmed request.
class PrizesRequestPage extends StatelessWidget {
  const PrizesRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Reads the provider directly: this route sits outside the tab's
    // PrizesViewModel provider.
    final provider = context.watch<PrizesProvider>();
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    final quantities = provider.selectionQuantities;
    // Built from the catalog + optimistic quantities, not selection.items,
    // so an in-flight debounced write can't hide a just-added row.
    final lines = provider.prizes
        .where((p) => (quantities[p.id] ?? 0) > 0)
        .toList();
    // Only rows on screen: Confirm must never wait on one that can't be fixed.
    final invalidItems = [
      for (final prize in lines) ?provider.invalidItemFor(prize.id),
    ];

    final totalUnits = provider.selectedUnitCount;
    final totalPoints = provider.selectedPointsTotal;

    return Scaffold(
      backgroundColor: p.bgCanvas,
      // pinnedButton: Confirm / Continue shopping must clear the home
      // indicator on gesture nav, not just button nav
      body: AppSafeArea(
        pinnedButton: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: back, then title + count
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PrizesCircleButton(
                    icon: rtl
                        ? PhosphorIconsBold.arrowRight
                        : PhosphorIconsBold.arrowLeft,
                    onTap: () => context.pop(),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    l10n.prizesRequestTitle.toUpperCase(),
                    style: prizesHeadline(context, size: 28),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    l10n.prizesItemsCount(totalUnits),
                    style: context.eventText
                        .style(EventTextKind.bodySm)
                        .copyWith(color: p.textSecondary),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Lines
            Expanded(
              child: lines.isEmpty
                  ? const _EmptyRequest()
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      physics: const ClampingScrollPhysics(),
                      itemCount: lines.length + (invalidItems.isEmpty ? 0 : 1),
                      separatorBuilder: (_, _) => SizedBox(height: 12.h),
                      itemBuilder: (_, i) {
                        if (invalidItems.isNotEmpty && i == 0) {
                          return PrizesInvalidItemsAlert(
                            items: invalidItems,
                            prizeTitleFor: (id) =>
                                provider.prizeById(id)?.title ?? '',
                          );
                        }
                        final prize = lines[invalidItems.isEmpty ? i : i - 1];
                        final isInvalid =
                            provider.invalidItemFor(prize.id) != null;
                        final qty = quantities[prize.id] ?? 0;
                        return RedemptionLineRow(
                          title: prize.title,
                          image: prize.displayImage,
                          unitPoints: prize.requiredPoints,
                          quantity: qty,
                          isInvalid: isInvalid,
                          trailing: SelectionRowControl(
                            quantity: qty,
                            // Disabled at maxSelectable (cap + stock) and on
                            // an invalid line
                            onIncrement: isInvalid || qty >= prize.maxSelectable
                                ? null
                                : () => provider.increment(prize.id),
                            onDecrement: () => provider.decrement(prize.id),
                            isSyncing: provider.isSelectionPending,
                          ),
                        );
                      },
                    ),
            ),

            // Footer
            if (lines.isNotEmpty)
              _Footer(
                totalPoints: totalPoints,
                canConfirm: invalidItems.isEmpty,
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyRequest extends StatelessWidget {
  const _EmptyRequest();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
        child: EventEmptyState(
          icon: PhosphorIconsRegular.gift,
          title: l10n.prizesRequestEmpty,
        ),
      ),
    );
  }
}

class _Footer extends StatefulWidget {
  final int totalPoints;

  /// False while a line is invalid: Confirm is dimmed until it's fixed.
  final bool canConfirm;

  const _Footer({required this.totalPoints, required this.canConfirm});

  @override
  State<_Footer> createState() => _FooterState();
}

class _FooterState extends State<_Footer> {
  bool _isConfirming = false;

  Future<void> _confirm() async {
    final provider = context.read<PrizesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = AppLocalizations.of(context)!;

    setState(() => _isConfirming = true);

    // confirmReservation() awaits flushPendingSelection() internally, so a
    // just-tapped stepper can't be lost by confirming too fast.
    final ok = await provider.confirmReservation();

    if (!mounted) return;
    setState(() => _isConfirming = false);

    if (ok) {
      // Pop; the tab re-renders as the confirmed-request screen itself.
      router.pop();
      return;
    }

    // Stock/cap conflicts come with per-item details: show the same sheet
    // the grid uses instead of a snackbar.
    final invalidItems = provider.reservationInvalidItems;
    if (invalidItems != null && invalidItems.isNotEmpty) {
      provider.clearReservationInvalidItems();
      if (!mounted) return;
      await showPrizeSelectionInvalidSheet(
        context,
        items: invalidItems,
        prizeTitleFor: (id) => provider.prizeById(id)?.title ?? '',
      );
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(provider.reservationError ?? l10n.prizesGenericError),
        backgroundColor: context.eventColors.statusDangerFg,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: p.bgSurfaceRaised,
              borderRadius: context.eventRadii.xl,
              border: Border.all(color: p.borderDefault),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.prizesTotalLabel.toUpperCase(),
                  style: prizesHeadline(context, size: 18),
                ),
                SizedBox(width: 12.w),
                Flexible(
                  child: PrizePoints(
                    points: widget.totalPoints,
                    headline: true,
                    size: 32,
                    boltSize: 28,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          PrizesButton(
            text: l10n.prizesConfirmRequest,
            isEnabled: widget.canConfirm,
            isLoading: _isConfirming,
            onPressed: _isConfirming ? null : _confirm,
          ),
          SizedBox(height: 12.h),
          PrizesButton(
            text: l10n.prizesContinueShopping,
            kind: PrizesButtonKind.secondary,
            onPressed: _isConfirming ? null : () => context.pop(),
          ),
        ],
      ),
    );
  }
}
