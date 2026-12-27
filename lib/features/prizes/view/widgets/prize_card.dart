import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/prize/prize_model.dart';
import 'package:fwz/features/prizes/model/prize_card_state.dart';
import 'package:fwz/features/prizes/view/widgets/prize_quantity_stepper.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// 2-column grid card for every [PrizeCardState]: media with state pills,
/// then title, points and the state's control.
class PrizeCard extends StatelessWidget {
  final PrizeModel prize;
  final PrizeCardState state;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  /// Debounced save pending: the stepper spins without blocking taps.
  final bool isSelectionPending;

  /// One more unit fits the balance; false dims "+" (button and stepper).
  final bool canAffordOneMore;

  /// Why the basket line is invalid ([PrizeCardState.invalid] only).
  final String? invalidMessage;

  const PrizeCard({
    super.key,
    required this.prize,
    required this.state,
    required this.quantity,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
    this.isSelectionPending = false,
    this.canAffordOneMore = true,
    this.invalidMessage,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final dimmed = isDimmedState(state);
    final isInvalid = state == PrizeCardState.invalid;

    return GestureDetector(
      onTap: opensDetailSheet(state) ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: p.bgSurface,
          borderRadius: context.eventRadii.xl,
        ),
        // Border painted over the children, so the media block can't
        // cover its top edge
        foregroundDecoration: BoxDecoration(
          borderRadius: context.eventRadii.xl,
          border: isInvalid
              ? Border.all(color: p.statusDangerFg, width: 1.5)
              : Border.all(color: p.borderDefault),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _MediaBlock(prize: prize, state: state, dimmed: dimmed),
            // Natural height; the grid rows size to content
            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    prize.title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: prizesHeadline(
                      context,
                      size: 18,
                      color: dimmed ? p.textTertiary : p.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _BottomRow(
                    prize: prize,
                    state: state,
                    quantity: quantity,
                    onIncrement: onIncrement,
                    onDecrement: onDecrement,
                    isSelectionPending: isSelectionPending,
                    canAffordOneMore: canAffordOneMore,
                  ),
                  if (isInvalid && invalidMessage != null) ...[
                    SizedBox(height: 8.h),
                    Text(
                      invalidMessage!,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText
                          .style(EventTextKind.metaMedium)
                          .copyWith(color: p.statusDangerFg),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Media block on the shared art gradient: artwork, category badge and
/// state pill.
class _MediaBlock extends StatelessWidget {
  final PrizeModel prize;
  final PrizeCardState state;
  final bool dimmed;

  const _MediaBlock({
    required this.prize,
    required this.state,
    required this.dimmed,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final image = prize.displayImage;

    return SizedBox(
      height: 120.h,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: p.artGradient,
              ),
            ),
          ),
          if (image != null && image.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(14.r),
              child: AppNetworkImage(imageUrl: image, fit: BoxFit.contain),
            )
          else
            Center(
              // Placeholder glyph on brand/purple
              child: PhosphorIcon(
                PhosphorIconsFill.gift,
                size: 56.r,
                color: dimmed ? p.textTertiary : p.actionSecondaryFg,
              ),
            ),

          // Washes the artwork out for sold-out / locked
          if (dimmed)
            ColoredBox(color: p.bgSurfaceRaised.withValues(alpha: 0.6)),

          // Category badge, top-start
          PositionedDirectional(
            top: 8.h,
            start: 8.w,
            child: Container(
              width: 28.r,
              height: 28.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.stateHover,
                borderRadius: context.eventRadii.full,
                border: Border.all(color: p.borderDefault),
              ),
              child: PhosphorIcon(
                PhosphorIconsFill.gameController,
                size: 14.r,
                color: p.textPrimary,
              ),
            ),
          ),

          // State pill, bottom-centre over the artwork
          if (state == PrizeCardState.soldOut)
            Align(
              alignment: const Alignment(0, 0.82),
              child: _Pill(
                label: l10n.prizesSoldOutPill,
                textColor: context.eventMediaColors.statusDangerFg,
                fill: MediaColors.scrim72,
                border: context.eventMediaColors.statusDangerFg.withValues(
                  alpha: 0.4,
                ),
              ),
            )
          else if (state == PrizeCardState.redeemed)
            Align(
              alignment: const Alignment(0, 0.82),
              child: _Pill(
                label: l10n.prizesRedeemedPill(
                  prize.myQuantity,
                  prize.maxPerUser,
                ),
                textColor: p.statusWarningFg,
                fill: p.statusWarningBg,
                border: p.statusWarningBorder,
                icon: PhosphorIconsFill.gameController,
              ),
            )
          else if (state == PrizeCardState.locked)
            Align(
              alignment: const Alignment(0, 0.82),
              child: _LockedTiersPill(types: prize.lockedBoxTicketTypes),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color fill;
  final Color? border;
  final IconData? icon;

  const _Pill({
    required this.label,
    required this.textColor,
    required this.fill,
    this.border,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 140.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: context.eventRadii.full,
        border: border != null ? Border.all(color: border!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            PhosphorIcon(icon!, size: 12.r, color: textColor),
            SizedBox(width: 4.w),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: prizesPillLabel(context, textColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lock pill listing every eligible tier (PrizeModel.lockedBoxTicketTypes):
/// one tier on one line; several stack under the lock icon.
class _LockedTiersPill extends StatelessWidget {
  final List<PrizeTicketTypeRef> types;

  const _LockedTiersPill({required this.types});

  @override
  Widget build(BuildContext context) {
    // No eligible tier: no pill (the caption still explains)
    if (types.isEmpty) return const SizedBox.shrink();

    final fg = MediaColors.text;
    final labelStyle = prizesPillLabel(context, fg);

    if (types.length == 1) {
      return Container(
        constraints: BoxConstraints(maxWidth: 140.w),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: MediaColors.scrim72,
          borderRadius: context.eventRadii.full,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(PhosphorIconsFill.lock, size: 12.r, color: fg),
            SizedBox(width: 4.w),
            Flexible(
              child: Text(
                types.first.title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      constraints: BoxConstraints(maxWidth: 120.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: MediaColors.scrim72,
        borderRadius: context.eventRadii.full,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(PhosphorIconsFill.lock, size: 12.r, color: fg),
          for (final t in types)
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                t.title.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
        ],
      ),
    );
  }
}

/// Points row plus the state's control (or the locked caption).
class _BottomRow extends StatelessWidget {
  final PrizeModel prize;
  final PrizeCardState state;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool isSelectionPending;
  final bool canAffordOneMore;

  const _BottomRow({
    required this.prize,
    required this.state,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.isSelectionPending,
    required this.canAffordOneMore,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final dimmed = isDimmedState(state);

    final points = PrizePoints(points: prize.requiredPoints, muted: dimmed);

    // Locked: caption under the points row; other states put the control
    // beside it.
    if (state == PrizeCardState.locked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 32.r,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: points,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            l10n.prizesUpgradeToUnlock,
            style: context.eventText
                .style(EventTextKind.metaMedium)
                .copyWith(color: p.textAccent),
          ),
        ],
      );
    }

    return SizedBox(
      height: 32.r,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(child: points),
          SizedBox(width: 6.w),
          _Control(
            state: state,
            prize: prize,
            quantity: quantity,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
            isSelectionPending: isSelectionPending,
            canAffordOneMore: canAffordOneMore,
          ),
        ],
      ),
    );
  }
}

class _Control extends StatelessWidget {
  final PrizeCardState state;
  final PrizeModel prize;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool isSelectionPending;
  final bool canAffordOneMore;

  const _Control({
    required this.state,
    required this.prize,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.isSelectionPending,
    required this.canAffordOneMore,
  });

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case PrizeCardState.soldOut:
      case PrizeCardState.locked:
      case PrizeCardState.browseOnly:
        return const SizedBox.shrink();

      // Allowance used up: the pill sits on the artwork; "+" shows disabled
      case PrizeCardState.redeemed:
        return const _AddButton(onTap: null);

      case PrizeCardState.selected:
      case PrizeCardState.invalid:
        return PrizeQuantityStepper(
          quantity: quantity,
          compact: true,
          removeIconAtOne: true,
          // Dims "+" at maxSelectable (cap + stock), when points run out or
          // on an invalid line
          onIncrement:
              (state == PrizeCardState.invalid ||
                  quantity >= prize.maxSelectable ||
                  !canAffordOneMore)
              ? null
              : onIncrement,
          onDecrement: onDecrement,
          isSyncing: isSelectionPending,
        );

      case PrizeCardState.available:
        // Dims and stops responding when points run out
        return _AddButton(onTap: canAffordOneMore ? onIncrement : null);
    }
  }
}

/// 32-px orange "+" square; surface/track and muted when [onTap] is null.
class _AddButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32.r,
        height: 32.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? p.actionPrimaryBg : p.bgSurfaceRaised,
          borderRadius: context.eventRadii.md,
        ),
        child: PhosphorIcon(
          PhosphorIconsBold.plus,
          size: 16.r,
          color: enabled ? p.textOnPrimary : p.textTertiary,
        ),
      ),
    );
  }
}
