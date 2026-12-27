import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Which raffle list the page is showing. Named rather than a bool so
/// call sites read as intent instead of `isMy: true`.
enum RafflesTab { all, mine }

/// All / My Raffles toggle: a plain two-state control (no TabController
/// needed); labels are passed in.
class RafflesToggle extends StatelessWidget {
  final RafflesTab selected;
  final ValueChanged<RafflesTab> onChanged;
  final String allLabel;
  final String myLabel;

  const RafflesToggle({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.allLabel,
    required this.myLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46.h,
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurface,
        borderRadius: context.eventRadii.lg,
        border: Border.all(color: context.eventColors.borderDefault),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              label: allLabel,
              isActive: selected == RafflesTab.all,
              onTap: () => onChanged(RafflesTab.all),
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: _Tab(
              label: myLabel,
              isActive: selected == RafflesTab.mine,
              onTap: () => onChanged(RafflesTab.mine),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40.h,
        decoration: BoxDecoration(
          color: isActive
              ? context.eventColors.actionPrimaryBg
              : Colors.transparent,
          borderRadius: context.eventRadii.lg,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.eventText.style(EventTextKind.bodyLgMedium).copyWith(color: (isActive
                ? context.eventColors.textOnPrimary
                : context.eventColors.textPrimary)),
        ),
      ),
    );
  }
}
