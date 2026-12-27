import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/avatar_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/view/pages/profile/profile_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Signed-in header: 64 avatar ring, then "WELCOME, {NAME}" over
/// "@username".
class ProfileHeader extends StatelessWidget {
  final ProfileViewModel vm;
  final bool isDark;

  const ProfileHeader({super.key, required this.vm, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final size = 64.r;

    return Row(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => Theme.of(context).colorScheme.outline), width: 1.5),
          ),
          child: ClipOval(
            child: AvatarImage(size: size, iconSize: 30.r),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            // Default layout centres the child; keep the text beside the
            // avatar.
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [...previous, ?current],
            ),
            child: vm.isRefreshing
                ? Column(
                    key: const ValueKey('s'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(
                        width: 160,
                        height: 20,
                        borderRadius: context.eventRadii.pxOr(EventRadiusToken.sm, fwz: 6),
                      ),
                      SizedBox(height: 4.h),
                      ShimmerBox(
                        width: 90,
                        height: 14,
                        borderRadius: context.eventRadii.pxOr(EventRadiusToken.sm, fwz: 4),
                      ),
                    ],
                  )
                : Column(
                    key: const ValueKey('t'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.welcomeGreeting} ${vm.displayName}'
                            .toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.eventText.or(EventTextKind.titleMd, fwz: theme.textTheme.displaySmall?.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          fontStyle: FontStyle.normal,
                          height: 22 / 18,
                          color: context.eventColorOr((p) => p.textPrimary, fwz: () => Theme.of(context).colorScheme.onPrimary),
                        ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => Theme.of(context).colorScheme.onPrimary)),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '@${vm.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.eventText.or(EventTextKind.bodySmLoose, fwz: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12.5.sp,
                          color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer),
                        ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer)),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
