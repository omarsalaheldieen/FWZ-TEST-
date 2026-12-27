import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/event_location.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/features/my_tickets/model/my_tickets_args.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_tickets_body.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_tickets_search_bar.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_tickets_tab_toggle.dart';
import 'package:fwz/features/my_tickets/view_model/my_tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// My Tickets page: the open event's tickets, with search plus active and
/// history tabs.
class MyTicketsPage extends StatelessWidget {
  final MyTicketsArgs? args;
  const MyTicketsPage({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MyTicketsViewModel(
        initialTab: args?.initialTab ?? MyTicketsTab.active,
        // Same event rule as the Tickets catalog.
        eventId: EventScope.requestEventId,
      ),
      child: const _MyTicketsView(),
    );
  }
}

class _MyTicketsView extends StatefulWidget {
  const _MyTicketsView();

  @override
  State<_MyTicketsView> createState() => _MyTicketsViewState();
}

class _MyTicketsViewState extends State<_MyTicketsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MyTicketsViewModel>().load(context);
      }
    });
  }

  Future<void> _onRefresh() {
    return context.read<MyTicketsViewModel>().refresh(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyTicketsViewModel>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.eventColorOr((p) => p.bgCanvas, fwz: () => context.appColors.background),
      body: AppSafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(
              title: l10n.myTicketsTitle,
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(currentEventLocation()),
            ),
            SizedBox(height: 20.h),

            // Search bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: MyTicketsSearchBar(onChanged: vm.updateSearchQuery),
            ),
            SizedBox(height: 16.h),

            // Toggle
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: MyTicketsTabToggle(
                selected: vm.selectedTab,
                onTabSelected: vm.selectTab,
              ),
            ),
            SizedBox(height: 16.h),

            // Body with pull-to-refresh
            Expanded(
              child: FwzRefreshWrapper(
                onRefresh: _onRefresh,
                child: MyTicketsBody(vm: vm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
