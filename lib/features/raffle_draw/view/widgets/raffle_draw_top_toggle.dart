import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum RaffleDrawTopTab { raffles, winners }

/// Raffles List / Winners List toggle, styled like the activations toggle.
class RaffleDrawTopToggle extends StatelessWidget {
  final RaffleDrawTopTab selected;
  final ValueChanged<RaffleDrawTopTab> onSelected;
  const RaffleDrawTopToggle({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: theme.colorScheme.primary),
      ),
      padding: EdgeInsets.all(3.r),
      child: Row(
        children: [
          _TabButton(
            label: l10n.raffleDrawToggleRafflesList,
            isSelected: selected == RaffleDrawTopTab.raffles,
            onTap: () => onSelected(RaffleDrawTopTab.raffles),
          ),
          SizedBox(width: 10.w),
          _TabButton(
            label: l10n.raffleDrawToggleWinnersList,
            isSelected: selected == RaffleDrawTopTab.winners,
            onTap: () => onSelected(RaffleDrawTopTab.winners),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          height: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              height: 1,
              fontSize: 15.sp,
              color: (isSelected
                  ? context.appColors.onAccent
                  : context.appColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}
