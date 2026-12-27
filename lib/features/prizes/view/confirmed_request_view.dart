import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/data/models/prize/redemption_model.dart';
import 'package:fwz/features/prizes/view/widgets/prize_confirm_sheet.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/features/prizes/view/widgets/redemption_line_row.dart';
import 'package:fwz/features/prizes/view/widgets/reservation_countdown.dart';
import 'package:fwz/features/prizes/view_model/prizes_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Confirmed-request screen inside the Prizes tab: countdown, reduce-only
/// lines and Cancel Request, each behind a confirm sheet.
class ConfirmedRequestView extends StatelessWidget {
  final RedemptionReservationModel reservation;

  const ConfirmedRequestView({super.key, required this.reservation});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PrizesViewModel>();
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      children: [
        // Success medallion
        Center(
          child: PrizesMedallion(
            icon: PhosphorIconsRegular.clock,
            accent: p.statusSuccessFg,
            fill: p.statusSuccessBg,
            border: p.statusSuccessBorder,
            size: 88,
          ),
        ),
        SizedBox(height: 24.h),

        // Title
        Text(
          l10n.prizesRequestDoneTitle.toUpperCase(),
          textAlign: TextAlign.center,
          style: prizesHeadline(context, size: 28),
        ),
        SizedBox(height: 12.h),

        // Note
        Text(
          l10n.prizesRequestDoneBody,
          textAlign: TextAlign.center,
          style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: p.textSecondary),
        ),
        SizedBox(height: 24.h),

        // Countdown
        ReservationCountdown(
          reservation: reservation,
          onExpired: vm.onReservationExpired,
        ),
        SizedBox(height: 24.h),

        // Lines (reduce-only)
        for (final item in reservation.items) ...[
          RedemptionLineRow(
            title: item.title,
            image: item.image,
            unitPoints: item.unitPoints,
            quantity: item.quantity,
            trailing: ReservationRowControl(
              quantity: item.quantity,
              isBusy: vm.isMutatingReservation,
              onChanged: (next) => _onQuantityChanged(
                context,
                vm: vm,
                item: item,
                nextQuantity: next,
              ),
            ),
          ),
          SizedBox(height: 12.h),
        ],

        SizedBox(height: 12.h),

        // Cancel
        PrizesButton(
          text: l10n.prizesCancelRequest,
          kind: PrizesButtonKind.secondary,
          isEnabled: !vm.isMutatingReservation,
          onPressed: () => _onCancelRequest(context, vm),
        ),
      ],
    );
  }

  // Actions
  Future<void> _onQuantityChanged(
    BuildContext context, {
    required PrizesViewModel vm,
    required RedemptionReservationItem item,
    required int nextQuantity,
  }) async {
    final l10n = AppLocalizations.of(context)!;

    // Only removing a line entirely gets a confirm sheet; plain decrements
    // stay one tap.
    if (nextQuantity <= 0) {
      // onConfirm runs the mutation inside the sheet (YES shows loading)
      await showPrizeConfirmSheet(
        context,
        title: l10n.prizesConfirmRemovalTitle,
        message: l10n.prizesConfirmRemovalBody(item.title),
        confirmLabel: l10n.prizesConfirmYes,
        cancelLabel: l10n.prizesConfirmNo,
        onConfirm: () =>
            vm.updateReservationQuantity(item.prizeId, nextQuantity),
      );
      return;
    }

    await vm.updateReservationQuantity(item.prizeId, nextQuantity);
  }

  Future<void> _onCancelRequest(
    BuildContext context,
    PrizesViewModel vm,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    // The sheet runs the cancel itself, as above
    await showPrizeConfirmSheet(
      context,
      title: l10n.prizesCancelRequestTitle,
      message: l10n.prizesCancelRequestBody,
      confirmLabel: l10n.prizesConfirmYes,
      cancelLabel: l10n.prizesConfirmNo,
      onConfirm: vm.cancelReservation,
    );
  }
}
