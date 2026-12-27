import 'package:fwz/common/sheets/action_error_sheet.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// invalid: red XCircle (generic failure); warning: orange Warning (a known
/// business rule, e.g. no open entry or already won).
enum RaffleDrawScanFeedbackVariant { invalid, warning }

/// Raffle-draw error sheet: maps [variant] onto the shared action error
/// sheet.
Future<void> showRaffleDrawScanErrorSheet(
  BuildContext context, {
  required RaffleDrawScanFeedbackVariant variant,
  required String title,
  required String subtitle,
  String? buttonText,
}) {
  final l10n = AppLocalizations.of(context)!;
  final accent = variant == RaffleDrawScanFeedbackVariant.invalid
      ? context.appColors.danger
      : context.appColors.warning;
  final icon = variant == RaffleDrawScanFeedbackVariant.invalid
      ? PhosphorIconsBold.xCircle
      : PhosphorIconsBold.warning;

  return showActionErrorSheet(
    context,
    accentColor: accent,
    icon: icon,
    title: title,
    subtitle: subtitle,
    // "Next Scan" by default; draw/resolve failures pass their own copy
    buttonText: buttonText ?? l10n.raffleDrawScanNextButton,
  );
}
