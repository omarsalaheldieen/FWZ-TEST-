import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/app/providers/navigation_mode_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Safe-area padding for the app (a Padding, not SafeArea, so descendants
/// still see the real insets). Not for pages inside HomePage's tab Scaffold.
class AppSafeArea extends StatelessWidget {
  final Widget child;

  /// Also reserve the top inset (default true, like SafeArea).
  final bool top;

  /// Extra gap on top of the standard pinned-button gap; rarely needed.
  /// A design-space value (e.g. `4`, not `4.h`), scaled internally.
  final double extraButtonNavGap;

  /// The child ends with a pinned, tappable element; uses
  /// [pinnedButtonBottomInset] instead of [bottomInset].
  final bool pinnedButton;

  const AppSafeArea({
    super.key,
    required this.child,
    this.top = true,
    this.extraButtonNavGap = 0,
    this.pinnedButton = false,
  });

  /// Standard extra gap for a pinned button on button-style nav.
  static const double _kPinnedButtonExtraGap = 0;

  /// Raw top inset for callers that can't use the wrapper.
  static double topInset(BuildContext context) =>
      MediaQuery.of(context).padding.top;

  /// Bottom inset for general content (slivers, manual padding): 0 on
  /// gesture nav, else the system inset plus [extraButtonNavGap].
  static double bottomInset(
    BuildContext context, {
    double extraButtonNavGap = 0,
  }) {
    final isButtonNav = context.watch<NavigationModeProvider>().isButtonNav;
    if (!isButtonNav) return 0;
    final systemInset = MediaQuery.of(context).padding.bottom;
    return systemInset + extraButtonNavGap.h;
  }

  /// Bottom inset for a pinned, tappable element: always the system inset
  /// (tap targets must clear the home indicator), plus the gap on button nav.
  static double pinnedButtonBottomInset(
    BuildContext context, {
    double extraButtonNavGap = 0,
  }) {
    final isButtonNav = context.watch<NavigationModeProvider>().isButtonNav;
    final systemInset = MediaQuery.of(context).padding.bottom;
    return systemInset +
        (isButtonNav ? (_kPinnedButtonExtraGap + extraButtonNavGap).h : 0);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = pinnedButton
        ? pinnedButtonBottomInset(context, extraButtonNavGap: extraButtonNavGap)
        : bottomInset(context, extraButtonNavGap: extraButtonNavGap);
    final topInset = top ? MediaQuery.of(context).padding.top : 0.0;

    return Padding(
      padding: EdgeInsets.only(top: topInset, bottom: bottom),
      child: child,
    );
  }
}
