import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Shows the confirmation bottom sheet as a modal.
Future<void> showConfirmActionSheet(
  BuildContext context, {
  required String title,
  required String message,
  String? icon,
  IconData? iconData,
  required String confirmLabel,
  required String cancelLabel,
  required Future<void> Function() onConfirm,
  Color? actionColor,
  // Soft tinted circle behind the icon (opt-in)
  bool iconHasBackground = false,
  bool closeOnConfirm = false,
}) {
  assert(
    icon != null || iconData != null,
    'showConfirmActionSheet needs either icon (svg asset path) or iconData (a Phosphor IconData)',
  );
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ConfirmActionSheet(
      title: title,
      message: message,
      icon: icon,
      iconData: iconData,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      onConfirm: onConfirm,
      actionColor: actionColor,
      iconHasBackground: iconHasBackground,
      closeOnConfirm: closeOnConfirm,
    ),
  );
}

/// Confirmation sheet in the opener's theme. [onConfirm] may throw
/// [SheetError]; [closeOnConfirm] closes it after a successful confirm.
class ConfirmActionSheet extends StatefulWidget {
  final String title;
  final String message;
  // Pass exactly one: [icon] (svg asset path) or [iconData] (a *Bold icon)
  final String? icon;
  final IconData? iconData;
  final String confirmLabel;
  final String cancelLabel;
  final Future<void> Function() onConfirm;
  final Color? actionColor;
  final bool iconHasBackground;
  final bool closeOnConfirm;

  const ConfirmActionSheet({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.iconData,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    this.actionColor,
    this.iconHasBackground = false,
    this.closeOnConfirm = false,
  }) : assert(icon != null || iconData != null);

  @override
  State<ConfirmActionSheet> createState() => _ConfirmActionSheetState();
}

class _ConfirmActionSheetState extends State<ConfirmActionSheet> {
  bool _isLoading = false;
  String? _error;

  Future<void> _handleConfirm() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.onConfirm();
      if (widget.closeOnConfirm) {
        _close();
        return;
      }
    } on _SheetError catch (e) {
      // Caller threw _SheetError to surface a message inside the sheet
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      // Unexpected error — swallow, loading will reset in finally
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Removes this sheet's route only, even if [onConfirm] navigated (a
  /// screen pushed over the sheet stays).
  void _close() {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = context.appColors;
    final border = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () => colors.border,
    );
    final actionColor =
        widget.actionColor ??
        context.eventColorOr((p) => p.statusDangerFg, fwz: () => colors.danger);
    final borderButton = actionColor;

    final sheetBg = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => isDark ? colors.background : Colors.white,
    );

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
        border: Border(
          top: BorderSide(color: border.withValues(alpha: 0.4), width: 1),
        ),
      ),
      padding: EdgeInsets.only(
        left: 32.w,
        right: 32.w,
        top: 12.h,
        // Keyboard inset only; AppSafeArea handles the bottom clearance.
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.textSecondary,
                  fwz: () => theme.colorScheme.onSecondaryContainer,
                ),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 12.h),

            // Icon badge tinted with actionColor
            Center(
              child: widget.iconHasBackground
                  ? Container(
                      width: 96.r,
                      height: 96.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: actionColor.withValues(alpha: 0.12),
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.full,
                          fwz: 999,
                        ),
                      ),
                      child: widget.iconData != null
                          ? PhosphorIcon(
                              widget.iconData!,
                              size: 48.r,
                              color: actionColor,
                            )
                          : SvgPicture.asset(
                              widget.icon!,
                              width: 56.r,
                              height: 56.r,
                              colorFilter: ColorFilter.mode(
                                actionColor,
                                BlendMode.srcIn,
                              ),
                            ),
                    )
                  : widget.iconData != null
                  ? PhosphorIcon(
                      widget.iconData!,
                      size: 90.r,
                      color: actionColor,
                    )
                  : SvgPicture.asset(
                      widget.icon!,
                      width: 100.w,
                      height: 100.h,
                      colorFilter: ColorFilter.mode(
                        actionColor,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
            SizedBox(height: 20.h),

            // Title
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: context.eventText.or(
                EventTextKind.displaySm,
                fwz: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 28.sp,
                  height: 1.3,
                ),
              ),
            ),
            SizedBox(height: 8.h),

            // Message
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.bodyMd,
                    fwz: theme.textTheme.titleMedium?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => theme.colorScheme.onSecondaryContainer,
                      ),
                      fontWeight: FontWeight.w400,
                      height: 1.6,
                    ),
                  )
                  ?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
            ),

            // Error (shown by VM via _SheetError)
            if (_error != null) ...[
              SizedBox(height: 12.h),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: context.eventText
                    .or(
                      EventTextKind.bodySm,
                      fwz: theme.textTheme.bodySmall?.copyWith(
                        color: actionColor,
                      ),
                    )
                    ?.copyWith(color: actionColor),
              ),
            ],

            SizedBox(height: 32.h),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: widget.confirmLabel,
                    isLoading: _isLoading,
                    isEnabled: !_isLoading,
                    buttonColor: actionColor,
                    loaderColor: actionColor,
                    onPressed: _handleConfirm,
                    // White fails contrast on the bright success colour.
                    textColor: context.eventColorOr(
                      (p) => p.textOnStatus,
                      fwz: () => actionColor == AppColors.success
                          ? AppColors.lightText
                          : Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SizedBox(
                    height: 48.h,
                    child: TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: context.eventRadii.or(
                            EventRadiusToken.md,
                            fwz: 12,
                          ),
                          side: BorderSide(
                            color: _isLoading
                                ? borderButton.withValues(alpha: 0.2)
                                : borderButton.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      child: Text(
                        widget.cancelLabel,
                        style: context.eventText
                            .or(
                              EventTextKind.buttonLg,
                              fwz: theme.textTheme.titleMedium?.copyWith(
                                color: _isLoading
                                    ? borderButton.withValues(alpha: 0.4)
                                    : borderButton,
                              ),
                            )
                            ?.copyWith(
                              color: _isLoading
                                  ? borderButton.withValues(alpha: 0.4)
                                  : borderButton,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Small gap; AppSafeArea owns the real bottom clearance.
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

/// Throw this from [onConfirm] to surface an error message inside the sheet
/// without closing it.
class _SheetError implements Exception {
  final String message;
  const _SheetError(this.message);
}

/// Public helper so VMs can surface errors in the sheet.
class SheetError extends _SheetError {
  const SheetError(super.message);
}
