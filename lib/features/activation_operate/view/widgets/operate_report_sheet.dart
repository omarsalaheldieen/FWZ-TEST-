import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/participation/participation_report_reason.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the sheet. Resolves to the chosen (reason, details) pair if the
/// operator submitted, or null if they cancelled/dismissed.
Future<(String reason, String details)?> showOperateReportSheet(
  BuildContext context, {
  required String queueLabel,
  String? playerName,
}) {
  return showModalBottomSheet<(String, String)?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        OperateReportSheet(queueLabel: queueLabel, playerName: playerName),
  );
}

/// "Report participant" sheet: reason list plus optional details (the
/// asterisk is shown, but empty details are allowed).
class OperateReportSheet extends StatefulWidget {
  final String queueLabel;
  final String? playerName;
  const OperateReportSheet({
    super.key,
    required this.queueLabel,
    this.playerName,
  });

  @override
  State<OperateReportSheet> createState() => _OperateReportSheetState();
}

class _OperateReportSheetState extends State<OperateReportSheet> {
  String? _selectedReason;
  final _detailsController = TextEditingController();

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  String _reasonLabel(AppLocalizations l10n, String reason) {
    switch (reason) {
      case ParticipationReportReason.noShow:
        return l10n.operateReportReasonNoShow;
      case ParticipationReportReason.ruleViolation:
        return l10n.operateReportReasonRuleViolation;
      case ParticipationReportReason.technicalIssue:
        return l10n.operateReportReasonTechnicalIssue;
      case ParticipationReportReason.disruptiveBehavior:
        return l10n.operateReportReasonDisruptiveBehavior;
      case ParticipationReportReason.other:
      default:
        return l10n.operateReportReasonOther;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final sheetBg = context.appColors.surface;
    final titleColor = context.appColors.ink;
    final subtitleColor = context.appColors.hint;
    final fieldBg = context.appColors.surface;
    final fieldBorder = context.appColors.border;
    final hintColor = context.appColors.hint;
    final submitBg = Theme.of(context).colorScheme.primary;
    final submitFg = context.appColors.onAccent;
    final cancelBorder = Theme.of(context).colorScheme.primary;
    final cancelFg = context.appColors.ink;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 8.h),
      constraints: BoxConstraints(maxHeight: 0.85.sh),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: context.appColors.sheetHandle,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Text(
                l10n.operateReportSheetTitle,
                style: TextStyle(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                (widget.playerName != null && widget.playerName!.isNotEmpty)
                    ? '${widget.playerName} · ${widget.queueLabel}'
                    : widget.queueLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15.sp, color: subtitleColor),
              ),
              SizedBox(height: 10.h),
              for (final reason in ParticipationReportReason.all) ...[
                _ReasonTile(
                  label: _reasonLabel(l10n, reason),
                  isSelected: _selectedReason == reason,
                  onTap: () => setState(() => _selectedReason = reason),
                ),
              ],
              SizedBox(height: 8.h),
              Row(
                children: [
                  Text(
                    l10n.operateReportDetailsLabel,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w900,
                      color: titleColor,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    '*',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.appColors.danger,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Container(
                decoration: BoxDecoration(
                  color: fieldBg,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: fieldBorder),
                ),
                padding: EdgeInsets.all(12.r),
                child: TextField(
                  controller: _detailsController,
                  maxLines: 4,
                  minLines: 3,
                  style: TextStyle(fontSize: 15.sp, color: titleColor),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: l10n.operateReportDetailsHint,
                    hintStyle: TextStyle(fontSize: 15.sp, color: hintColor),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              CustomButton(
                text: l10n.operateReportSubmitButton,
                isEnabled: _selectedReason != null,
                onPressed: () => Navigator.of(
                  context,
                ).pop((_selectedReason!, _detailsController.text.trim())),
                buttonColor: submitBg,
                textColor: submitFg,
                loaderColor: submitFg,
              ),
              SizedBox(height: 8.h),
              CustomButton(
                text: l10n.operateCancelButton,
                onPressed: () => Navigator.of(context).pop(),
                buttonColor: Colors.transparent,
                textColor: cancelFg,
                borderColor: cancelBorder,
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ReasonTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final radioBorder = context.appColors.border;
    final radioBg = context.appColors.surface;
    final textColor = context.appColors.ink;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 8.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isSelected
                ? accent.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: radioBg,
                border: Border.all(color: isSelected ? accent : radioBorder),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Container(
                      width: 11.r,
                      height: 11.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 15.sp, color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
