import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Sheet title row: optional back button, centred title, close button.
class TicketSheetHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final VoidCallback onClose;

  const TicketSheetHeader({
    super.key,
    required this.title,
    this.onBack,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (onBack != null)
          _RoundIconButton(icon: PhosphorIconsBold.arrowLeft, onTap: onBack!)
        else
          SizedBox(width: 32.r),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: context.eventText.or(
              EventTextKind.titleMd,
              fwz: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
              ),
            ),
          ),
        ),
        _RoundIconButton(icon: PhosphorIconsBold.x, onTap: onClose),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32.r,
        height: 32.r,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
          border: Border.all(
            color: context.eventColorOr(
              (p) => p.borderDefault,
              fwz: () => theme.colorScheme.outline,
            ),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 16.r,
          color: context.eventColorOr(
            (p) => p.textSecondary,
            fwz: () => theme.colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}
