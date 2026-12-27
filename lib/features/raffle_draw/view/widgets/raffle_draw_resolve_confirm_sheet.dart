import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Confirm sheet before resolving a drawn participant: a required note,
/// Submit and No. Returns the note, or null when dismissed.
Future<String?> showRaffleDrawResolveConfirmSheet(
  BuildContext context, {
  required String title,
  required String participantName,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RaffleDrawResolveConfirmSheet(
      title: title,
      participantName: participantName,
    ),
  );
}

class _RaffleDrawResolveConfirmSheet extends StatefulWidget {
  final String title;
  final String participantName;
  const _RaffleDrawResolveConfirmSheet({
    required this.title,
    required this.participantName,
  });

  @override
  State<_RaffleDrawResolveConfirmSheet> createState() =>
      _RaffleDrawResolveConfirmSheetState();
}

class _RaffleDrawResolveConfirmSheetState
    extends State<_RaffleDrawResolveConfirmSheet> {
  final _controller = TextEditingController();
  bool _hasNote = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sheetBg = context.appColors.surface;
    final textColor = context.appColors.ink;
    final subText = context.appColors.inkMuted;
    final border = context.appColors.border;
    final hintColor = context.appColors.hint;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 12.h,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: border,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 26.sp,
                fontWeight: FontWeight.w900,
                color: textColor,
                height: 1.15,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              widget.participantName,
              style: TextStyle(fontSize: 16.sp, color: subText),
            ),
            SizedBox(height: 20.h),
            Text(
              l10n.raffleDrawNoteLabel,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              height: 130.h,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                border: Border.all(color: border),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                onChanged: (v) =>
                    setState(() => _hasNote = v.trim().isNotEmpty),
                style: TextStyle(fontSize: 14.sp, color: textColor),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: l10n.raffleDrawNoteHint,
                  hintStyle: TextStyle(fontSize: 14.sp, color: hintColor),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            CustomButton(
              text: l10n.raffleDrawSubmitButton,
              isEnabled: _hasNote,
              onPressed: () =>
                  Navigator.of(context).pop(_controller.text.trim()),
            ),
            SizedBox(height: 10.h),
            CustomButton(
              text: l10n.raffleDrawConfirmNoButton,
              buttonColor: Colors.transparent,
              textColor: textColor,
              borderColor: Theme.of(context).colorScheme.primary,
              onPressed: () => Navigator.of(context).pop(),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}
