import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Filter-as-you-type search over the loaded raffle catalog.
class RaffleDrawRafflesSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const RaffleDrawRafflesSearchBar({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fieldBg = context.appColors.surface;
    final border = context.appColors.border;
    final textColor = context.appColors.ink;
    final hintColor = context.appColors.hint;

    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: fieldBg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          PhosphorIcon(
            PhosphorIconsBold.magnifyingGlass,
            size: 18.r,
            color: hintColor,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: TextStyle(fontSize: 14.sp, color: textColor),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: l10n.raffleDrawRafflesSearchHint,
                hintStyle: TextStyle(fontSize: 14.sp, color: hintColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
