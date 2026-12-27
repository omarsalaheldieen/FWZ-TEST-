import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/score/score_admin_user_list_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Column labels matching [ScoreAdminUserRow]'s two columns.
class ScoreAdminUserTableHeader extends StatelessWidget {
  final String usernameLabel;
  final String nameLabel;
  const ScoreAdminUserTableHeader({
    super.key,
    required this.usernameLabel,
    required this.nameLabel,
  });

  @override
  Widget build(BuildContext context) {
    final labelColor = context.appColors.hint;
    final style = TextStyle(
      fontSize: 11.sp,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
      color: labelColor,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(usernameLabel.toUpperCase(), style: style),
          ),
          Expanded(flex: 5, child: Text(nameLabel.toUpperCase(), style: style)),
        ],
      ),
    );
  }
}

/// User table row (username | name); a tap scores that user by username.
class ScoreAdminUserRow extends StatelessWidget {
  final ScoreAdminUserListItemModel user;
  final bool isLoading;
  final VoidCallback onTap;

  const ScoreAdminUserRow({
    super.key,
    required this.user,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = context.appColors.surface;
    final border = context.appColors.border;
    final textColor = context.appColors.ink;
    final subColor = context.appColors.hint;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                user.username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Text(
                user.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: subColor,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            if (isLoading)
              SizedBox(
                width: 16.r,
                height: 16.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            else
              PhosphorIcon(
                PhosphorIconsBold.caretRight,
                size: 16.r,
                color: subColor,
              ),
          ],
        ),
      ),
    );
  }
}
