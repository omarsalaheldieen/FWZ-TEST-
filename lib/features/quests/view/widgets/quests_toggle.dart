import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/quests/view/widgets/quests_style.dart';
import 'package:material_ui/material_ui.dart';

/// Which quest list the page is showing.
enum QuestsTab { all, finished }

/// All / Finished toggle; a feature-local copy of RafflesToggle.
class QuestsToggle extends StatelessWidget {
  final QuestsTab selected;
  final ValueChanged<QuestsTab> onChanged;
  final String allLabel;
  final String finishedLabel;

  const QuestsToggle({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.allLabel,
    required this.finishedLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Container(
      height: 46.h,
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.lg,
        border: Border.all(color: p.borderDefault),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              label: allLabel,
              isActive: selected == QuestsTab.all,
              onTap: () => onChanged(QuestsTab.all),
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: _Tab(
              label: finishedLabel,
              isActive: selected == QuestsTab.finished,
              onTap: () => onChanged(QuestsTab.finished),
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
    final p = context.eventColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isActive ? p.actionPrimaryBg : Colors.transparent,
          border: Border.all(
            color: isActive ? p.actionPrimaryBorder : Colors.transparent,
          ),
          borderRadius: context.eventRadii.lg,
        ),
        alignment: Alignment.center,
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: questsHeadline(
            context,
            size: 14,
            weight: FontWeight.w700,
            color: isActive ? p.textOnPrimary : p.textPrimary,
          )?.copyWith(letterSpacing: rtl ? 0 : 1.2),
        ),
      ),
    );
  }
}
