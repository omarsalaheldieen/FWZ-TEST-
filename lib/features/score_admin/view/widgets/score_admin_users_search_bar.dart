import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// User search like RaffleDrawSearchBar: submits on the button or keyboard
/// (a remote GET /users?search=), not as you type.
class ScoreAdminUsersSearchBar extends StatefulWidget {
  final ValueChanged<String?> onSearch;
  final bool isSearching;

  const ScoreAdminUsersSearchBar({
    super.key,
    required this.onSearch,
    required this.isSearching,
  });

  @override
  State<ScoreAdminUsersSearchBar> createState() =>
      _ScoreAdminUsersSearchBarState();
}

class _ScoreAdminUsersSearchBarState extends State<ScoreAdminUsersSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    widget.onSearch(_controller.text.trim());
  }

  void _clear() {
    _controller.clear();
    FocusScope.of(context).unfocus();
    widget.onSearch(null);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fieldBg = context.appColors.surface;
    final border = context.appColors.border;
    final textColor = context.appColors.ink;
    final hintColor = context.appColors.hint;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            height: 48.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: fieldBg,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _submit(),
                    textInputAction: TextInputAction.search,
                    style: TextStyle(fontSize: 14.sp, color: textColor),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: l10n.scoreAdminUsersSearchHint,
                      hintStyle: TextStyle(fontSize: 14.sp, color: hintColor),
                    ),
                  ),
                ),
                if (_controller.text.isNotEmpty)
                  GestureDetector(
                    onTap: _clear,
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      PhosphorIconsBold.xCircle,
                      size: 18.r,
                      color: hintColor,
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8.w),
        GestureDetector(
          onTap: widget.isSearching ? null : _submit,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: widget.isSearching
                ? Center(
                    child: FwzSpinner(
                      size: 20.r,
                      color: context.appColors.onAccent,
                    ),
                  )
                : Icon(
                    PhosphorIconsBold.magnifyingGlass,
                    size: 20.r,
                    color: context.appColors.onAccent,
                  ),
          ),
        ),
      ],
    );
  }
}
