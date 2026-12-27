import 'dart:ui' show ImageFilter;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/view/widgets/qr_bottom_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

/// Guest version of the QR sheet: a locked, blurred QR and a login/register
/// button.
class QrGuestSheet extends StatelessWidget {
  final VoidCallback onLogin;

  const QrGuestSheet({super.key, required this.onLogin});

  /// Opens the sheet; the login button closes it and opens login over the
  /// page [context] belongs to.
  static Future<void> show(BuildContext context) {
    final returnTo = AuthGate.currentLocation(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: context.eventColors.textTertiary.withValues(alpha: 0.5),
      builder: (sheetContext) => QrGuestSheet(
        onLogin: () {
          Navigator.of(sheetContext).pop();
          AuthGate.openLogin(context, returnTo: returnTo);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = context.eventColors.textTertiary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        32.w,
        16.h,
        32.w,
        32.h + AppSafeArea.bottomInset(context),
      ),
      decoration: BoxDecoration(
        color: context.eventColors.bgCanvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 50.w,
            height: 5.h,
            decoration: BoxDecoration(
              color: context.eventColors.bgSurfaceRaised,
              borderRadius: BorderRadius.circular(3.r),
            ),
          ),
          SizedBox(height: 16.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _CloseButton(color: muted),
          ),
          SizedBox(height: 24.h),
          // Avatar placeholder
          Container(
            width: 96.r,
            height: 96.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: muted, width: 2),
            ),
            child: PhosphorIcon(
              PhosphorIconsRegular.user,
              size: 52.r,
              color: muted,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.qrGuestTitle,
            textAlign: TextAlign.center,
            style: context.eventText
                .style(EventTextKind.titleLg)
                .copyWith(color: context.eventColors.textPrimary),
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.qrGuestMessage,
            textAlign: TextAlign.center,
            style: context.eventText
                .style(EventTextKind.bodySmLoose)
                .copyWith(color: context.eventColors.textSecondary),
          ),
          SizedBox(height: 24.h),
          const _LockedQr(),
          SizedBox(height: 24.h),
          CustomButton(
            text: l10n.guestLoginRegisterCta,
            onPressed: onLogin,
            height: 48,
            fontSize: 16,
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  final Color color;

  const _CloseButton({required this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).closeButtonTooltip,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 28.r,
          height: 28.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: context.eventRadii.full,
            border: Border.all(color: color),
          ),
          child: PhosphorIcon(PhosphorIconsRegular.x, size: 20.r, color: color),
        ),
      ),
    );
  }
}

/// Blurred sample QR inside the corner brackets, with a lock badge.
class _LockedQr extends StatelessWidget {
  const _LockedQr();

  /// Sample payload: only drawn blurred, never scannable.
  static const _sampleData = 'fwz-guest';

  @override
  Widget build(BuildContext context) {
    final bracket = context.eventColors.actionPrimaryBg;
    final stroke = 7.r;

    return SizedBox(
      width: 210.r,
      height: 210.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Padding(
              // The painter strokes on the edges; keep it inside the box.
              padding: EdgeInsets.all(stroke / 2),
              child: CustomPaint(
                painter: QrCornerBracketsPainter(
                  color: bracket,
                  strokeWidth: stroke,
                  cornerRadius: 12.r,
                  armLength: 52.r,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(30.r),
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: PrettyQrView.data(
                data: _sampleData,
                decoration: PrettyQrDecoration(
                  shape: PrettyQrSmoothSymbol(
                    color: context.eventColors.textTertiary.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 45.r,
            height: 45.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.eventColors.actionPrimaryBg,
              shape: BoxShape.circle,
            ),
            child: PhosphorIcon(
              PhosphorIconsFill.lock,
              size: 20.r,
              color: context.eventColors.textOnPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
