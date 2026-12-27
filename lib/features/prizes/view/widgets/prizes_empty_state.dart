import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// The catalog itself is empty.
class PrizesEmptyState extends StatelessWidget {
  const PrizesEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
        child: EventEmptyState(
          icon: PhosphorIconsRegular.gift,
          title: l10n.prizesEmptyTitle,
          body: l10n.prizesEmptyBody,
        ),
      ),
    );
  }
}

/// The search matched nothing (kept apart from the empty catalog state).
class PrizesSearchEmptyState extends StatelessWidget {
  const PrizesSearchEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
      child: EventEmptyState(
        icon: PhosphorIconsRegular.magnifyingGlass,
        title: l10n.prizesSearchEmpty,
      ),
    );
  }
}
