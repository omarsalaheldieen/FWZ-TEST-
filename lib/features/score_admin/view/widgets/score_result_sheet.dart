import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/sheets/confirm_action_sheet.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/score/score_admin_result_model.dart';
import 'package:fwz/features/score_admin/view_model/score_admin_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Scan result + adjust sheet: user details and a confirmed Add/Deduct
/// amount, which hides after the first successful adjust.
Future<void> showScoreResultSheet(
  BuildContext context, {
  required ScoreAdminViewModel vm,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ScoreResultSheet(vm: vm),
  );
}

class _ScoreResultSheet extends StatefulWidget {
  final ScoreAdminViewModel vm;
  const _ScoreResultSheet({required this.vm});

  @override
  State<_ScoreResultSheet> createState() => _ScoreResultSheetState();
}

class _ScoreResultSheetState extends State<_ScoreResultSheet> {
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleTap(
    BuildContext context,
    ScoreAdjustOperation operation,
    ScoreAdjustResultModel current,
    int amount,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final isAdd = operation == ScoreAdjustOperation.add;
    final actionColor = isAdd
        ? context.appColors.success
        : context.appColors.danger;

    await showConfirmActionSheet(
      context,
      title: isAdd ? l10n.scoreAdminAddingTitle : l10n.scoreAdminDeductingTitle,
      message: isAdd
          ? l10n.scoreAdminAddingBody(amount, current.name)
          : l10n.scoreAdminDeductingBody(amount, current.name),
      iconData: isAdd
          ? PhosphorIconsBold.plusCircle
          : PhosphorIconsBold.minusCircle,
      iconHasBackground: true,
      actionColor: actionColor,
      confirmLabel: l10n.operateRemoveConfirmYes,
      cancelLabel: l10n.operateRemoveConfirmNo,
      onConfirm: () async {
        try {
          await widget.vm.submitAdjust(operation, amount);
          if (context.mounted) Navigator.of(context).pop();
        } on DioException catch (e) {
          final message = e.error is AppError
              ? AppErrorMapper.map(e.error as AppError, context)
              : AppErrorMapper.map(
                  AppError(code: AppErrorCode.unknown),
                  context,
                );
          throw SheetError(message);
        } catch (_) {
          throw SheetError(
            AppErrorMapper.map(AppError(code: AppErrorCode.unknown), context),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.vm,
      builder: (context, _) {
        final result = widget.vm.result;
        if (result == null) return const SizedBox.shrink();

        final showActions = !widget.vm.hasAdjusted;
        final amount = int.tryParse(_amountController.text.trim());
        final canSubmit =
            !widget.vm.isAdjusting && amount != null && amount > 0;

        // Tapping empty space closes the keyboard
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Container(
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            padding: EdgeInsets.only(
              left: 24.w,
              right: 24.w,
              top: 12.h,
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: AppSafeArea(
              top: true,
              pinnedButton: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle + close button
                  SizedBox(
                    height: 28.r,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 40.w,
                            height: 4.h,
                            decoration: BoxDecoration(
                              color: context.appColors.sheetHandle,
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 28.r,
                              height: 28.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: context.appColors.hint,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                PhosphorIconsBold.x,
                                size: 14.r,
                                color: context.appColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Avatar: a person glyph (the response has no avatar URL)
                  Container(
                    width: 96.r,
                    height: 96.r,
                    decoration: BoxDecoration(
                      color: context.appColors.success.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 72.r,
                        height: 72.r,
                        decoration: BoxDecoration(
                          color: context.appColors.success,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          PhosphorIconsFill.user,
                          size: 36.r,
                          color: context.appColors.onAccent,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    result.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w900,
                      color: context.appColors.ink,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Details card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: context.appColors.ink.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border(
                        left: BorderSide(
                          color: context.appColors.success,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _DetailColumn(
                                label: l10n.scoreAdminUserNameLabel,
                                value: result.name,
                              ),
                            ),
                            Expanded(
                              child: _DetailColumn(
                                label: l10n.scoreAdminTicketTypeLabel,
                                value: result.ticketType ?? '\u2014',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),
                        _DetailColumn(
                          label: l10n.scoreAdminScoreLabel,
                          value: '${result.currentScore}',
                        ),
                      ],
                    ),
                  ),

                  if (showActions) ...[
                    SizedBox(height: 20.h),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.scoreAdminScoreLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.sp,
                          color: context.appColors.ink,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        color: context.appColors.ink,
                        fontSize: 16.sp,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(color: context.appColors.hint),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 14.h,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: context.appColors.hint),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                            color: context.appColors.success,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: l10n.scoreAdminAddButton,
                            icon: PhosphorIconsBold.plusCircle,
                            iconLeading: true,
                            isEnabled: canSubmit,
                            buttonColor: context.appColors.success,
                            textColor: context.appColors.onAccent,
                            onPressed: amount == null
                                ? null
                                : () => _handleTap(
                                    context,
                                    ScoreAdjustOperation.add,
                                    result,
                                    amount,
                                  ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: CustomButton(
                            text: l10n.scoreAdminDeductButton,
                            icon: PhosphorIconsBold.minusCircle,
                            iconLeading: true,
                            isEnabled: canSubmit,
                            buttonColor: context.appColors.danger,
                            textColor: Colors.white,
                            onPressed: amount == null
                                ? null
                                : () => _handleTap(
                                    context,
                                    ScoreAdjustOperation.deduct,
                                    result,
                                    amount,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailColumn extends StatelessWidget {
  final String label;
  final String value;
  const _DetailColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: context.appColors.inkMuted, fontSize: 13.sp),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            color: context.appColors.ink,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
