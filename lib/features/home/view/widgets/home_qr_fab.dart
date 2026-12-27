import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/model/home_model.dart';
import 'package:fwz/features/home/view/widgets/qr_bottom_sheet.dart';
import 'package:fwz/features/home/view/widgets/qr_guest_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Center diamond QR button of the event page; opens the user's QR sheet
/// (guests get the locked version with a login button).
class HomeQrFab extends StatelessWidget {
  /// Name, username and QR code shown on the sheet, read at tap time.
  final HomeModel Function() model;

  /// Called on every tap (analytics).
  final VoidCallback? onOpened;

  const HomeQrFab({super.key, required this.model, this.onOpened});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fill = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => colors.navAction,
    );

    return GestureDetector(
      onTap: () {
        onOpened?.call();
        AuthGate.resolve(
          context,
          guest: () => QrGuestSheet.show(context),
          signedIn: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            barrierColor: context.eventColorOr(
              (p) => p.bgOverlay,
              fwz: () => Colors.black.withValues(alpha: 0.6),
            ),
            builder: (_) => QrBottomSheet(model: model()),
          ),
        );
      },
      child: Transform.rotate(
        angle: 0.785398, // 45 degrees — whole button rotates into diamond
        child: Container(
          width: 64.r,
          height: 64.r,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: context.eventRadii.lg,
            border: colors.isFwz
                ? null
                : Border.all(color: context.eventColors.actionPrimaryBorder),
            boxShadow: [
              BoxShadow(
                color: context.eventColorOr(
                  (p) => p.primaryGlow,
                  fwz: () => fill.withValues(alpha: 0.8),
                ),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: Transform.rotate(
              angle: -0.785398,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: PhosphorIcon(
                  PhosphorIconsBold.qrCode,
                  size: 45.r,
                  color: context.eventColorOr(
                    (p) => p.textOnPrimary,
                    fwz: () => colors.onNavAction,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
