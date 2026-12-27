import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

/// Plain-Navigator push with the app's normal page transition (like
/// raffleDrawNormalPageRoute); used to open ScoreAdminScanPage.
Route<T> scoreAdminNormalPageRoute<T>(Widget child) {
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
