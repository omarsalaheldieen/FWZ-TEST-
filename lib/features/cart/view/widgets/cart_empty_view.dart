import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Empty cart, in the shared event empty-state card so it follows the
/// open event's theme like the rest of the purchase flow.
class CartEmptyView extends StatelessWidget {
  const CartEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
        child: EventEmptyState(
          icon: PhosphorIconsRegular.shoppingCart,
          title: l10n.cartEmptyLabel,
        ),
      ),
    );
  }
}
