import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/data/models/raffle/raffle_drawn_event.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Strobe state of the raffle win screen: trophy, the server's message
/// and a close X, in fixed colours that read on both shades.
class RaffleWinFlickerBody extends StatelessWidget {
  final RaffleDrawnEvent event;

  const RaffleWinFlickerBody({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = context.eventMediaColors.bgCanvas;
    final iconColor = context.eventMediaColors.bgCanvas;

    return AppSafeArea(
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(
                    PhosphorIconsFill.trophy,
                    size: 96.r,
                    color: iconColor,
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    event.winScreenMessage.isNotEmpty
                        ? event.winScreenMessage
                        : l10n.raffleWinTitle,
                    textAlign: TextAlign.center,
                    style: context.eventText.style(EventTextKind.displayXl).copyWith(color: textColor),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    l10n.raffleWinSubtitle,
                    textAlign: TextAlign.center,
                    style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: textColor),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 4.h,
            right: 0,
            child: _CloseButton(color: iconColor),
          ),
        ],
      ),
    );
  }
}

/// Close X (a separate copy of the static body's).
class _CloseButton extends StatelessWidget {
  final Color color;

  const _CloseButton({required this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.of(context).maybePop(),
      icon: PhosphorIcon(PhosphorIconsBold.x, size: 22.r, color: color),
    );
  }
}
