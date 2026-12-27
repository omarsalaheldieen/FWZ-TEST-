import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Edits the checkpoint label sent with entry scans. Returns the new label,
/// '' when cleared, or null when dismissed.
Future<String?> showCheckpointLabelSheet(
  BuildContext context, {
  String? initialValue,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CheckpointLabelSheet(initialValue: initialValue),
  );
}

class _CheckpointLabelSheet extends StatefulWidget {
  final String? initialValue;

  const _CheckpointLabelSheet({this.initialValue});

  @override
  State<_CheckpointLabelSheet> createState() => _CheckpointLabelSheetState();
}

class _CheckpointLabelSheetState extends State<_CheckpointLabelSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final hasInitial = (widget.initialValue ?? '').isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(FwzRadius.sheet.r),
          ),
        ),
        child: AppSafeArea(
          top: false,
          pinnedButton: true,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: colors.sheetHandle,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  l10n.ticketScanCheckpointSheetTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 18.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  l10n.ticketScanCheckpointSheetSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLength: 60,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
                  cursorColor: colors.accent,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: l10n.ticketScanCheckpointHint,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.hint,
                    ),
                    prefixIcon: Icon(
                      PhosphorIconsBold.mapPin,
                      size: 18.r,
                      color: colors.hint,
                    ),
                    filled: true,
                    fillColor: colors.surface,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: colors.accent),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                CustomButton(
                  text: l10n.ticketScanCheckpointSave,
                  buttonColor: colors.accent,
                  textColor: colors.onAccent,
                  onPressed: () =>
                      Navigator.of(context).pop(_controller.text.trim()),
                ),
                if (hasInitial) ...[
                  SizedBox(height: 8.h),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(''),
                    child: Text(
                      l10n.ticketScanCheckpointClear,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
