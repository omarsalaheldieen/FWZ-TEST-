import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_scan_error_sheet.dart';
import 'package:fwz/features/raffle_draw/view_model/raffle_draw_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';

/// Plain-Navigator push with the app's normal page transition (the same as
/// app_router's _buildPage: Cupertino on iOS, the slide on Android).
Route<T> raffleDrawNormalPageRoute<T>(Widget child) {
  if (Platform.isIOS) {
    return CupertinoPageRoute<T>(builder: (_) => child);
  }
  return PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => child,
    opaque: true,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slideIn =
          Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          );
      final slideOut =
          Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.3, 0.0),
          ).animate(
            CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          );
      return SlideTransition(
        position: slideOut,
        child: SlideTransition(position: slideIn, child: child),
      );
    },
  );
}

/// Draw-failure sheet for every draw entry point: warning style for
/// prize-exhausted or pool-empty, else red with the mapped message.
Future<void> showRaffleDrawError(
  BuildContext context,
  RaffleDrawViewModel vm,
) => _showRaffleDrawActionErrorSheet(
  context,
  RaffleDrawViewModel.unwrapError(vm.lastDrawError),
  fallbackMessage: AppLocalizations.of(context)!.raffleDrawDrawFailed,
);

/// Resolve-failure (Win/Lose/Report) sheet, same shape; a resolve to WON
/// can also hit RAFFLE_PRIZE_EXHAUSTED if the prize ran out meanwhile.
Future<void> showRaffleDrawResolveError(
  BuildContext context,
  RaffleDrawViewModel vm,
) => _showRaffleDrawActionErrorSheet(
  context,
  RaffleDrawViewModel.unwrapError(vm.lastResolveError),
  fallbackMessage: AppLocalizations.of(context)!.raffleDrawResolveFailed,
);

/// Shared routing on the inner AppError code (as for scan failures).
Future<void> _showRaffleDrawActionErrorSheet(
  BuildContext context,
  Object? inner, {
  required String fallbackMessage,
}) {
  final l10n = AppLocalizations.of(context)!;
  if (inner is AppError && inner.code == AppErrorCode.rafflePrizeExhausted) {
    return showRaffleDrawScanErrorSheet(
      context,
      variant: RaffleDrawScanFeedbackVariant.warning,
      title: l10n.raffleDrawPrizeExhaustedTitle,
      subtitle: l10n.errorRafflePrizeExhausted,
      buttonText: l10n.raffleDrawOkButton,
    );
  }
  // Nobody drawable: a "nothing left" state, so also the warning style
  if (inner is AppError && inner.code == AppErrorCode.rafflePoolEmpty) {
    return showRaffleDrawScanErrorSheet(
      context,
      variant: RaffleDrawScanFeedbackVariant.warning,
      title: l10n.raffleDrawPoolEmptyTitle,
      subtitle: l10n.errorRafflePoolEmpty,
      buttonText: l10n.raffleDrawOkButton,
    );
  }
  final message = inner is AppError
      ? AppErrorMapper.map(inner, context)
      : fallbackMessage;
  return showRaffleDrawScanErrorSheet(
    context,
    variant: RaffleDrawScanFeedbackVariant.invalid,
    title: l10n.raffleDrawActionErrorTitle,
    subtitle: message,
    buttonText: l10n.raffleDrawOkButton,
  );
}
