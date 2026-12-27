import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/features/my_queues/view/my_queues_view.dart';
import 'package:fwz/features/my_queues/view/widgets/my_queues_guest_view.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Queue tab page: the My Queues title over MyQueuesView. Guests get
/// [MyQueuesGuestView] and nothing is fetched.
class MyQueuesPage extends StatelessWidget {
  const MyQueuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final signedIn = context.watch<AppStateProvider>().isAuthenticated;

    if (!signedIn) return const MyQueuesGuestView();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
          child: Text(
            l10n.myQueuesTitle,
            style: context.eventText.style(EventTextKind.displayMd).copyWith(color: context.eventColors.textPrimary),
          ),
        ),
        const Expanded(child: MyQueuesView()),
      ],
    );
  }
}
