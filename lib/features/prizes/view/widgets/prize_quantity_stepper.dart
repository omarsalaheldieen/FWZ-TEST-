import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// The − n + stepper for the grid card, detail sheet and request screen.
/// A small spinner replaces the glyphs while a save is pending.
class PrizeQuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  /// Grid-card / row sizing (32 high) vs the roomier sheet size.
  final bool compact;

  /// A per-tap request is in flight (the detail sheet): shows the spinner
  /// and disables both buttons so a second tap can't race the first.
  final bool isBusy;

  /// A debounced save is pending: shows the spinner but keeps taps live so
  /// rapid "+" taps coalesce into one request.
  final bool isSyncing;

  /// Full width at the action-button height, buttons at the edges; used
  /// where it replaces the detail sheet's Add button.
  final bool expand;

  /// At quantity 1 the "−" becomes a red trash (same callback: it removes).
  final bool removeIconAtOne;

  const PrizeQuantityStepper({
    super.key,
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
    this.compact = false,
    this.isBusy = false,
    this.isSyncing = false,
    this.expand = false,
    this.removeIconAtOne = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    final btnSize = expand ? 40.r : (compact ? 28.r : 32.r);
    final iconSize = expand ? 20.r : 16.r;
    final showSpinner = isBusy || isSyncing;
    final isRemove = removeIconAtOne && quantity == 1;

    final valueText = Text(
      '$quantity',
      style: context.eventText.style(EventTextKind.bodyLgMedium).copyWith(color: p.textPrimary),
    );

    final minusButton = _StepButton(
      icon: isRemove ? PhosphorIconsFill.trash : PhosphorIconsBold.minus,
      size: btnSize,
      iconSize: iconSize,
      fill: isRemove ? p.statusDangerBg : p.bgSurfaceRaised,
      color: isRemove ? p.statusDangerFg : p.textPrimary,
      disabledFill: p.bgSurfaceRaised,
      disabledColor: p.textTertiary,
      isLoading: showSpinner,
      onTap: isBusy ? null : onDecrement,
    );
    final plusButton = _StepButton(
      icon: PhosphorIconsBold.plus,
      size: btnSize,
      iconSize: iconSize,
      fill: p.actionPrimaryBg,
      color: p.textOnPrimary,
      disabledFill: p.bgSurfaceRaised,
      disabledColor: p.textTertiary,
      isLoading: showSpinner,
      onTap: isBusy ? null : onIncrement,
    );

    if (expand) {
      return Container(
        width: double.infinity,
        height: 56.h,
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.md,
          border: Border.all(color: p.borderDefault),
        ),
        child: Row(
          children: [
            minusButton,
            // Value centered in whatever space the edge buttons leave
            Expanded(child: Center(child: valueText)),
            plusButton,
          ],
        ),
      );
    }

    return Container(
      height: compact ? 32.r : 40.r,
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.md,
        border: Border.all(color: p.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          minusButton,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 6.w : 10.w),
            child: valueText,
          ),
          plusButton,
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  final Color fill;
  final Color color;
  final Color disabledFill;
  final Color disabledColor;
  final bool isLoading;
  final VoidCallback? onTap;

  const _StepButton({
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.fill,
    required this.color,
    required this.disabledFill,
    required this.disabledColor,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = enabled ? color : disabledColor;
    return GestureDetector(
      onTap: onTap,
      // Keeps the tap target alive across the padded area, not just the
      // glyph box — these are small controls on a dense grid card.
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? fill : disabledFill,
          borderRadius: context.eventRadii.sm,
        ),
        // Plain spinner in place of the glyph only; the value stays visible.
        child: isLoading
            ? SizedBox(
                width: size * 0.5,
                height: size * 0.5,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(fg),
                ),
              )
            : PhosphorIcon(icon, size: iconSize, color: fg),
      ),
    );
  }
}
