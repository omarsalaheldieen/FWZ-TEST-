import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/model/home_content_model.dart';
import 'package:fwz/features/home/model/home_section_flags.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/coming_soon_blur.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Map and Agenda quick-action cards; each is blurred while its own live
/// flag is off.
class QuickActionsRow extends StatelessWidget {
  final List<QuickAction> actions;
  final ValueChanged<QuickActionType> onTap;
  final bool isLoading;

  const QuickActionsRow({
    super.key,
    required this.actions,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        child: Row(children: _buildShimmer(context)),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(children: _buildButtons(context)),
    );
  }

  /// Per-button live flag; the shop type is always live.
  static bool _isLive(QuickActionType type) {
    switch (type) {
      case QuickActionType.map:
        return HomeSectionFlags.mapLive;
      case QuickActionType.agenda:
        return HomeSectionFlags.agendaLive;
      case QuickActionType.shop:
        return true;
    }
  }

  List<Widget> _buildShimmer(BuildContext context) {
    return List.generate(
      2,
      (i) => [
        Expanded(
          child: ShimmerBox(
            width: double.infinity,
            height: 85.h,
            borderRadius: context.eventRadius.xl,
          ),
        ),
        if (i != 1) SizedBox(width: 12.w),
      ],
    ).expand((x) => x).toList();
  }

  List<Widget> _buildButtons(BuildContext context) {
    return [
      for (int i = 0; i < actions.length; i++) ...[
        Expanded(
          child: ComingSoonBlur(
            live: _isLive(actions[i].type),
            sigma: 4,
            child: _QuickActionButton(
              action: actions[i],
              onTap: () => onTap(actions[i].type),
            ),
          ),
        ),
        if (i != actions.length - 1) SizedBox(width: 12.w),
      ],
    ];
  }
}

class _QuickActionButton extends StatelessWidget {
  final QuickAction action;
  final VoidCallback onTap;

  const _QuickActionButton({required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        // Explicit full width: the blur's Stack gives loose constraints.
        width: double.infinity,
        height: 85.h,
        decoration: BoxDecoration(
          color: p.bgSurface,
          borderRadius: context.eventRadii.xl,
          border: Border.all(color: p.borderDefault, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIcon(p),
            SizedBox(height: 9.h),
            Text(
              action.label,
              style: context.eventText.style(EventTextKind.labelMd).copyWith(color: p.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  // Map icon/accent, Agenda icon/meta
  Widget _buildIcon(EventPalette p) {
    switch (action.type) {
      case QuickActionType.map:
        return PhosphorIcon(
          PhosphorIconsFill.mapTrifold,
          size: 28.r,
          color: p.actionPrimaryBg,
        );
      case QuickActionType.agenda:
        return PhosphorIcon(
          PhosphorIconsFill.calendarBlank,
          size: 28.r,
          color: p.actionPrimaryBg,
        );
      case QuickActionType.shop:
        // Not shown; kept for enum completeness
        return PhosphorIcon(
          PhosphorIconsBold.storefront,
          size: 28.r,
          color: p.actionPrimaryBg,
        );
    }
  }
}
