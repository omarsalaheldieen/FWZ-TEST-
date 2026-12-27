import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/activations/model/activation_sort.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Funnel button opening an anchored "Sort by" dropdown; tapping the active
/// pill again clears the sort.
class ActivationSortButton extends StatefulWidget {
  final ActivationSortField? sortField;
  final ActivationSortDirection winPointsDirection;
  final ActivationSortDirection waitQueueDirection;
  final void Function(
    ActivationSortField field,
    ActivationSortDirection direction,
  )
  onSelect;

  const ActivationSortButton({
    super.key,
    required this.sortField,
    required this.winPointsDirection,
    required this.waitQueueDirection,
    required this.onSelect,
  });

  @override
  State<ActivationSortButton> createState() => _ActivationSortButtonState();
}

class _ActivationSortButtonState extends State<ActivationSortButton> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;

  bool get _isOpen => _entry != null;

  void _toggle() => _isOpen ? _close() : _open();

  void _open() {
    final overlay = Overlay.of(context);
    _entry = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            // Transparent barrier — closes the dropdown on outside tap.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: Offset(0, 8.h),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: Material(
                  color: Colors.transparent,
                  child: _SortDropdownCard(
                    sortField: widget.sortField,
                    winPointsDirection: widget.winPointsDirection,
                    waitQueueDirection: widget.waitQueueDirection,
                    onSelect: (field, direction) {
                      widget.onSelect(field, direction);
                      _close();
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(_entry!);
    setState(() {});
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _entry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: GestureDetector(
        onTap: _toggle,
        child: Container(
          width: 48.r,
          height: 48.r,
          decoration: BoxDecoration(
            color: context.eventColors.bgSurface,
            borderRadius: context.eventRadii.full,
            border: Border.all(
              color: _isOpen
                  ? context.eventColors.borderFocus
                  : context.eventColors.borderDefault,
              width: 1,
            ),
          ),
          child: Center(
            child: PhosphorIcon(
              PhosphorIconsBold.funnelSimple,
              size: 22.r,
              color: context.eventColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

// Sort dropdown card
class _SortDropdownCard extends StatelessWidget {
  final ActivationSortField? sortField;
  final ActivationSortDirection winPointsDirection;
  final ActivationSortDirection waitQueueDirection;
  final void Function(
    ActivationSortField field,
    ActivationSortDirection direction,
  )
  onSelect;

  const _SortDropdownCard({
    required this.sortField,
    required this.winPointsDirection,
    required this.waitQueueDirection,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final surface = context.eventColors.bgSurfaceRaised;

    return Container(
      width: 170.w,
      margin: EdgeInsets.only(right: 16.w),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: context.eventColors.borderDefault, width: 1),
        boxShadow: [
          BoxShadow(
            color: ShadowColors.popover,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.activationsSortByTitle,
            style: context.eventText.style(EventTextKind.badgeWide),
          ),
          SizedBox(height: 14.h),
          _SortSection(
            title: l10n.activationsSortWinPoints,
            direction: winPointsDirection,
            isActive: sortField == ActivationSortField.winPoints,
            onSelect: (direction) =>
                onSelect(ActivationSortField.winPoints, direction),
          ),
          SizedBox(height: 14.h),
          _SortSection(
            title: l10n.activationsSortWaitQueue,
            direction: waitQueueDirection,
            isActive: sortField == ActivationSortField.waitQueue,
            onSelect: (direction) =>
                onSelect(ActivationSortField.waitQueue, direction),
          ),
        ],
      ),
    );
  }
}

class _SortSection extends StatelessWidget {
  final String title;
  final ActivationSortDirection direction;
  final bool isActive;
  final ValueChanged<ActivationSortDirection> onSelect;

  const _SortSection({
    required this.title,
    required this.direction,
    required this.isActive,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.eventText.style(EventTextKind.labelMd)),
        SizedBox(height: 8.h),
        _DirectionPill(
          label: l10n.activationsSortHighToLow,
          selected: isActive && direction == ActivationSortDirection.highToLow,
          onTap: () => onSelect(ActivationSortDirection.highToLow),
        ),
        SizedBox(height: 6.h),
        _DirectionPill(
          label: l10n.activationsSortLowToHigh,
          selected: isActive && direction == ActivationSortDirection.lowToHigh,
          onTap: () => onSelect(ActivationSortDirection.lowToHigh),
        ),
      ],
    );
  }
}

class _DirectionPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DirectionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: selected
              ? context.eventColors.actionPrimaryBg
              : Colors.transparent,
          borderRadius: context.eventRadii.full,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: context.eventText
              .style(EventTextKind.labelMd)
              .copyWith(
                color: selected ? context.eventColors.textOnPrimary : subText,
              ),
        ),
      ),
    );
  }
}
