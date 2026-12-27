import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Returns true when confirmed (and, if [onConfirm] was given, once it has
/// finished), false/null when dismissed or declined.
Future<bool?> showPrizeConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  Future<void> Function()? onConfirm,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PrizeConfirmSheet(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      onConfirm: onConfirm,
    ),
  );
}

/// Destructive YES/NO confirm sheet. With [onConfirm], YES loads until it
/// resolves (NO disabled), then pops true.
class _PrizeConfirmSheet extends StatefulWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final Future<void> Function()? onConfirm;

  const _PrizeConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.onConfirm,
  });

  @override
  State<_PrizeConfirmSheet> createState() => _PrizeConfirmSheetState();
}

class _PrizeConfirmSheetState extends State<_PrizeConfirmSheet> {
  bool _isConfirming = false;

  Future<void> _handleConfirm() async {
    final onConfirm = widget.onConfirm;
    if (onConfirm == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _isConfirming = true);
    await onConfirm();
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Container(
      decoration: BoxDecoration(
        color: p.bgCanvas,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
        border: Border(top: BorderSide(color: p.borderDefault)),
      ),
      child: AppSafeArea(
        top: false,
        pinnedButton: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PrizesSheetHandle(),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: PrizesCircleButton(
                  icon: PhosphorIconsBold.x,
                  // Same as NO; blocked while the request runs
                  onTap: _isConfirming
                      ? null
                      : () => Navigator.of(context).pop(false),
                ),
              ),
              PrizesMedallion(
                icon: PhosphorIconsRegular.warningCircle,
                accent: p.statusDangerFg,
                fill: p.statusDangerBg,
                border: p.statusDangerBorder,
              ),
              SizedBox(height: 16.h),
              Text(
                widget.title.toUpperCase(),
                textAlign: TextAlign.center,
                style: prizesHeadline(context, size: 26),
              ),
              SizedBox(height: 16.h),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: p.textSecondary),
              ),
              SizedBox(height: 24.h),
              PrizesButton(
                text: widget.confirmLabel,
                kind: PrizesButtonKind.danger,
                isLoading: _isConfirming,
                onPressed: _isConfirming ? null : _handleConfirm,
              ),
              SizedBox(height: 12.h),
              PrizesButton(
                text: widget.cancelLabel,
                kind: PrizesButtonKind.secondary,
                // Disabled while the request runs
                isEnabled: !_isConfirming,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
