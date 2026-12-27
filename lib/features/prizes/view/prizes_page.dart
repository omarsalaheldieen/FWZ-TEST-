import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/features/prizes/view/prizes_view.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Prizes tab (HomeTab.quests): page title plus [PrizesView]. No Scaffold or
/// bottom inset; it renders inside HomePage's Scaffold.
class PrizesPage extends StatelessWidget {
  const PrizesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
          child: Text(
            l10n.prizesPageTitle.toUpperCase(),
            style: prizesHeadline(context, size: 28),
          ),
        ),
        const Expanded(child: PrizesView()),
      ],
    );
  }
}
