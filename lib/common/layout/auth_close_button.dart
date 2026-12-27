import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Circular X that leaves the login/sign-up flow and keeps browsing as a
/// guest.
class AuthCloseButton extends StatelessWidget {
  const AuthCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: true,
        label: MaterialLocalizations.of(context).closeButtonTooltip,
        child: GestureDetector(
          onTap: () => AuthGate.closeAuthFlow(context),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 35.r,
            height: 35.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: context.eventColorOr((p) => p.borderDefault, fwz: () => Theme.of(context).colorScheme.outline),
                width: 1.5,
              ),
            ),
            child: Icon(
              PhosphorIconsBold.x,
              size: 18.r,
              color: context.eventColorOr((p) => p.textPrimary, fwz: () => Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
