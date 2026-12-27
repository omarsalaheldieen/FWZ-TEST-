import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/prize/prize_model.dart';
import 'package:fwz/data/models/prize/prize_selection_invalid_item.dart';
import 'package:fwz/features/prizes/model/prize_eligibility.dart';
import 'package:fwz/features/prizes/model/prize_invalid_item_message.dart';
import 'package:fwz/features/prizes/view/widgets/prize_quantity_stepper.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Hero height and how much stays visible above the card (the 28 difference
/// is the overlap); same values as ActivationDetailSheet.
const double _kPeekImageHeight = 193;
const double _kPeekVisibleHeight = 165;

/// Shows the sheet; [initialQuantity] seeds the control from the draft
/// selection (0 shows the Add button).
Future<void> showPrizeDetailSheet(
  BuildContext context, {
  required PrizeModel prize,
  required int initialQuantity,
  required void Function(int quantity) onAdd,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PrizeDetailSheet(
      prize: prize,
      initialQuantity: initialQuantity,
      onAdd: onAdd,
    ),
  );
}

/// Prize detail sheet: hero image, content card and a footer by state.
/// Each step awaits its save and shows failures inline.
class PrizeDetailSheet extends StatefulWidget {
  final PrizeModel prize;
  final int initialQuantity;
  final void Function(int quantity) onAdd;

  const PrizeDetailSheet({
    super.key,
    required this.prize,
    required this.initialQuantity,
    required this.onAdd,
  });

  @override
  State<PrizeDetailSheet> createState() => _PrizeDetailSheetState();
}

class _PrizeDetailSheetState extends State<PrizeDetailSheet> {
  late int _quantity;

  /// True from the tap until the awaited save in [_step] finishes.
  bool _isSubmitting = false;

  /// Last save failure, shown above the control (not the global popup).
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    // The real draft quantity, 0 included (the Add button state)
    _quantity = widget.initialQuantity
        .clamp(0, widget.prize.maxSelectable)
        .toInt();
  }

  /// Updates optimistically, then awaits the save; on failure resyncs from
  /// the provider and sets [_inlineError].
  Future<void> _step(int delta) async {
    if (_isSubmitting) return;
    final next = (_quantity + delta)
        .clamp(0, widget.prize.maxSelectable)
        .toInt();
    if (next == _quantity) return;

    setState(() {
      _quantity = next;
      _isSubmitting = true;
      _inlineError = null;
    });
    widget.onAdd(next);

    final outcome = await PrizesProvider.instance.flushSelectionForSheet();
    if (!mounted) return;

    if (outcome.success) {
      setState(() => _isSubmitting = false);
      return;
    }

    setState(() {
      _isSubmitting = false;
      _quantity = PrizesProvider.instance.quantityOf(widget.prize.id);
      _inlineError = _messageFor(outcome);
    });
  }

  /// Per-item wording (same l10n keys as the global popup), preferring the
  /// entry for this prize since the PUT covers the whole basket.
  String _messageFor(PrizeSelectionFlushOutcome outcome) {
    final l10n = AppLocalizations.of(context)!;
    final items = outcome.invalidItems;
    if (items != null && items.isNotEmpty) {
      final relevant = items.firstWhere(
        (i) => i.prizeId == widget.prize.id,
        orElse: () => items.first,
      );
      return prizeInvalidItemMessage(relevant, widget.prize.title, l10n);
    }
    return outcome.genericError ?? l10n.prizesLoadError;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prize = widget.prize;
    // Same rule as ActivationEligibility.isLockedFor; read once (check-in
    // can't happen while this modal is open).
    final hasCheckedInToday =
        UserTicketsProvider.instance.hasAnyUsedTicketToday;

    // Client-side tier check (same as the grid card), not prize.isEligible
    final isEligible = !prize.isTierLockedFor(UserTicketsProvider.instance);

    // Dims "+" when points run out; selectedPointsTotal already includes
    // the current tap (setQuantity runs synchronously).
    final canAffordOneMore =
        PrizesProvider.instance.balance >=
        PrizesProvider.instance.selectedPointsTotal + prize.requiredPoints;

    final sheetBg = context.eventColors.bgCanvas;

    // Content card overlapping the hero (like ActivationDetailSheet). The
    // top-only border plus radius and clip draws a curved top edge.
    final card = Container(
      decoration: BoxDecoration(
        color: sheetBg,
        border: Border(
          top: BorderSide(
            color: context.eventColors.borderDefault,
            width: 1.5.w,
          ),
        ),
        borderRadius: context.eventRadii.top(EventRadiusToken.xxxl),
      ),
      clipBehavior: Clip.antiAlias,
      // Cap measured after the peek, so the sheet never passes 85% height
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.of(context).size.height * 0.85 - _kPeekVisibleHeight.h,
      ),
      child: AppSafeArea(
        top: false,
        pinnedButton: true,
        // stretch, so the content fills the width and its start alignment
        // actually lands on the left
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DragHandle(),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24.w, 5.h, 24.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      prize.title,
                      style: context.eventText
                          .style(EventTextKind.displayMd)
                          .copyWith(color: context.eventColors.textPrimary),
                    ),
                    if (prize.description != null &&
                        prize.description!.trim().isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Text(
                        prize.description!.trim(),
                        style: context.eventText
                            .style(EventTextKind.bodyMd)
                            .copyWith(color: context.eventColors.textSecondary),
                      ),
                    ],
                    if (prize.maxPerUser > 0) ...[
                      SizedBox(height: 16.h),
                      Text(
                        l10n.prizesLimitPerAttendee(prize.maxPerUser),
                        style: context.eventText.style(EventTextKind.titleMd),
                      ),
                    ],
                    SizedBox(height: 16.h),
                    // Points only; the quantity control is in the footer
                    _PriceRow(points: prize.requiredPoints),
                    // Upgrade note only after check-in, when ineligible
                    if (hasCheckedInToday && !isEligible) ...[
                      SizedBox(height: 16.h),
                      _IneligibleNote(reason: prize.ineligibleReason),
                    ],
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
              child: _Footer(
                prize: prize,
                quantity: _quantity,
                hasCheckedInToday: hasCheckedInToday,
                isEligible: isEligible,
                isSubmitting: _isSubmitting,
                errorMessage: _inlineError,
                // Each tap saves via _step(); the sheet stays open.
                // maxSelectable covers the per-user cap and stock.
                onIncrement:
                    (_quantity >= prize.maxSelectable || !canAffordOneMore)
                    ? null
                    : () => _step(1),
                onDecrement: () => _step(-1),
              ),
            ),
          ],
        ),
      ),
    );

    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: _kPeekImageHeight.h,
          child: _HeroImage(prize: prize),
        ),
        // Only _kPeekVisibleHeight of the image stays uncovered; the card
        // rides over the rest, so its curved top sits ON the artwork.
        Padding(
          padding: EdgeInsets.only(top: _kPeekVisibleHeight.h),
          child: card,
        ),
      ],
    );
  }
}

/// Drag handle inside the content card (like ActivationDetailSheet).
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    // Center: the stretched Padding alone would pin the bar left
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Center(
        child: Container(
          width: 40.w,
          height: 4.h,
          decoration: BoxDecoration(
            color: context.eventColors.bgSurfaceRaised,
            borderRadius: context.eventRadii.full,
          ),
        ),
      ),
    );
  }
}

/// Hero image on an orange-to-raised gradient, with the close button.
class _HeroImage extends StatelessWidget {
  final PrizeModel prize;

  const _HeroImage({required this.prize});

  @override
  Widget build(BuildContext context) {
    // Full image first (same as displayImage)
    final image = prize.image ?? prize.thumbnail;

    // Sized by the parent Stack; rounded only at the top (the card covers
    // the bottom). Tune these insets to resize the image; the bottom is
    // larger because the card covers it.
    final horizontalInset = 20.w;
    final topInset = 10.h;
    final bottomInset = 30.h;

    return ClipRRect(
      borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: context.eventColors.artGradient,
              ),
            ),
          ),
          if (image != null && image.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalInset,
                topInset,
                horizontalInset,
                bottomInset,
              ),
              child: AppNetworkImage(imageUrl: image, fit: BoxFit.contain),
            )
          else
            Center(
              child: PhosphorIcon(
                PhosphorIconsRegular.gift,
                size: 64.r,
                color: MediaColors.text.withValues(alpha: 0.7),
              ),
            ),
          // Close button inside the uncovered strip, or the card buries it
          PositionedDirectional(
            top: 12.h,
            end: 12.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 34.r,
                height: 34.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: MediaColors.scrim72,
                  borderRadius: context.eventRadii.full,
                  border: Border.all(
                    color: context.eventColors.borderStrong,
                    width: 1.5,
                  ),
                ),
                child: PhosphorIcon(
                  PhosphorIconsBold.x,
                  size: 16.r,
                  color: MediaColors.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Points cost with a lightning icon.
class _PriceRow extends StatelessWidget {
  final int points;

  const _PriceRow({required this.points});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$points',
          style: context.eventText
              .style(EventTextKind.displaySm)
              .copyWith(color: context.eventColors.statusSuccessFg),
        ),
        SizedBox(width: 6.w),
        PhosphorIcon(
          PhosphorIconsFill.lightning,
          size: 20.r,
          color: context.eventColors.statusWarningFg,
        ),
      ],
    );
  }
}

/// Info-blue "upgrade your ticket" note.
class _IneligibleNote extends StatelessWidget {
  final String? reason;

  const _IneligibleNote({this.reason});

  /// The server may send a code (e.g. PRIZE_NOT_ELIGIBLE), not copy; text
  /// without spaces falls back to the localized body.
  bool _looksLikeCode(String value) => !value.contains(' ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final trimmed = reason?.trim();
    final body =
        (trimmed != null && trimmed.isNotEmpty && !_looksLikeCode(trimmed))
        ? trimmed
        : l10n.prizesUpgradeTicketBody;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColors.statusInfoBg,
        borderRadius: context.eventRadii.xl,
        border: Border.all(
          color: context.eventColors.statusInfoBorder,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(
            PhosphorIconsBold.info,
            size: 24.r,
            color: context.eventColors.statusInfoFg,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.prizesUpgradeTicketTitle,
                  style: context.eventText
                      .style(EventTextKind.labelMd)
                      .copyWith(color: context.eventColors.textPrimary),
                ),
                SizedBox(height: 4.h),
                Text(
                  body,
                  style: context.eventText
                      .style(EventTextKind.bodyMd)
                      .copyWith(color: context.eventColors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Footer control by state: redeemed, browse-only, upgrade or Add/stepper.
class _Footer extends StatelessWidget {
  final PrizeModel prize;
  final int quantity;
  final bool hasCheckedInToday;

  /// Client-side tier eligibility from PrizeDetailSheet.build().
  final bool isEligible;

  /// Save in flight: drives the button's loading and the stepper's isBusy.
  final bool isSubmitting;

  /// Last save failure, shown in red above the control.
  final String? errorMessage;

  /// Null dims "+" (cap, stock or points); a maxed-out prize has its own
  /// branch.
  final VoidCallback? onIncrement;
  final VoidCallback onDecrement;

  const _Footer({
    required this.prize,
    required this.quantity,
    required this.hasCheckedInToday,
    required this.isEligible,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Already maxed out: checked first, as in PrizeCardState
    if (prize.isMaxedOut) {
      return CustomButton(
        text: l10n.prizesRedeemedPill(prize.myQuantity, prize.maxPerUser),
        isEnabled: false,
      );
    }

    // Not checked in today: browse-only, no control
    if (!hasCheckedInToday) {
      return const SizedBox.shrink();
    }

    // Ineligible
    if (!isEligible) {
      // No tier to upgrade to: no CTA (it couldn't lead anywhere)
      if (prize.ticketTypes.isEmpty) return const SizedBox.shrink();

      // Upgrade CTA: opens the tickets flow
      return CustomButton(
        text: l10n.prizesUpgradeButton,
        onPressed: () {
          Navigator.of(context).pop();
          context.push(AppRoutes.tickets);
        },
      );
    }

    // Eligible: Add at 0, then a full-width stepper (like PrizeCard), with
    // any error shown above
    final Widget control;
    if (quantity == 0) {
      // Not maxed out here, so a null onIncrement means "can't afford one"
      control = CustomButton(
        text: l10n.prizesAddButton,
        onPressed: onIncrement,
        isEnabled: onIncrement != null,
        isLoading: isSubmitting,
      );
    } else {
      // Full width, the same footprint as the Add button
      control = PrizeQuantityStepper(
        quantity: quantity,
        onIncrement: onIncrement,
        onDecrement: onDecrement,
        expand: true,
        // isBusy (not isSyncing): each step awaits its save, so a second
        // tap would race instead of coalescing
        isBusy: isSubmitting,
      );
    }

    if (errorMessage == null) return control;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Text(
            errorMessage!,
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: context.eventColors.statusDangerFg),
          ),
        ),
        control,
      ],
    );
  }
}
