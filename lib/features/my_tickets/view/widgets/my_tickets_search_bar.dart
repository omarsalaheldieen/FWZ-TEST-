import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// My Tickets search field; filters by event or ticket-type title as you type.
class MyTicketsSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const MyTicketsSearchBar({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
        border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        children: [
          Icon(
            PhosphorIconsBold.magnifyingGlass,
            size: 20.r,
            color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              cursorColor: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => c.accent),
              style: context.eventText.or(EventTextKind.bodyLgMedium, fwz: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
              ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: l10n.myTicketsSearchHint,
                hintStyle: context.eventText.or(EventTextKind.bodyLgMedium, fwz: theme.textTheme.bodyMedium?.copyWith(
                  color: context.eventColorOr((p) => p.textTertiary, fwz: () => c.hint),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ))?.copyWith(color: context.eventColorOr((p) => p.textTertiary, fwz: () => c.hint)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
