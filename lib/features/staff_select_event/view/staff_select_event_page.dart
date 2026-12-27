import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/theme_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/theme/app_theme.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_scope.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/features/staff_home/view/widgets/staff_top_bar.dart';
import 'package:fwz/features/staff_home/view_model/staff_home_view_model.dart';
import 'package:fwz/features/staff_select_event/view/widgets/staff_event_card.dart';
import 'package:fwz/features/staff_select_event/view/widgets/staff_event_filter_chip.dart';
import 'package:fwz/features/staff_select_event/view/widgets/staff_info_card.dart';
import 'package:fwz/features/staff_select_event/view_model/staff_select_event_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff "Select event": the first screen after a staff login. Every
/// staff action runs against the event picked here.
class StaffSelectEventPage extends StatelessWidget {
  const StaffSelectEventPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Top bar (name, roles, theme toggle, sign-out) is staff home's.
        ChangeNotifierProvider<StaffHomeViewModel>(
          create: (ctx) => StaffHomeViewModel(
            appState: ctx.read<AppStateProvider>(),
            userProvider: ctx.read<UserProvider>(),
            themeProvider: ctx.read<ThemeProvider>(),
          ),
        ),
        ChangeNotifierProvider<StaffSelectEventViewModel>(
          create: (ctx) => StaffSelectEventViewModel(
            events: ctx.read<EventsProvider>(),
            staffEvent: ctx.read<StaffEventProvider>(),
          ),
        ),
      ],
      child: const AppThemeScope(
        theme: AppThemeChoice.fwz(),
        child: _StaffSelectEventView(),
      ),
    );
  }
}

class _StaffSelectEventView extends StatelessWidget {
  const _StaffSelectEventView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<StaffSelectEventViewModel>();
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: colors.background,
      body: AppSafeArea(
        child: Column(
          children: [
            const StaffTopBar(),
            Expanded(
              child: FwzRefreshWrapper(
                onRefresh: vm.refresh,
                child: ListView(
                  physics: const ClampingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                  children: [
                    // Heading
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: Text(
                        l10n.staffSelectEventTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      l10n.staffSelectEventSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.inkMuted,
                        height: 1.6,
                      ),
                    ),
                    SizedBox(height: 10.h),

                    // Filters
                    Row(
                      children: [
                        StaffEventFilterChip(
                          label: l10n.staffSelectEventFilterAll,
                          count: vm.allCount,
                          isSelected: vm.filter == StaffEventFilter.all,
                          onTap: () => vm.setFilter(StaffEventFilter.all),
                        ),
                        SizedBox(width: 8.w),
                        StaffEventFilterChip(
                          label: l10n.staffSelectEventFilterLive,
                          count: vm.liveCount,
                          isSelected: vm.filter == StaffEventFilter.live,
                          onTap: () => vm.setFilter(StaffEventFilter.live),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),

                    if (vm.isLoading)
                      const _EventsSkeleton()
                    else if (vm.hasError)
                      _MessageState(
                        icon: PhosphorIconsBold.wifiSlash,
                        message: l10n.staffSelectEventLoadError,
                        actionLabel: l10n.staffSelectEventRetry,
                        onAction: vm.refresh,
                      )
                    else if (vm.isEmpty)
                      _MessageState(
                        icon: PhosphorIconsBold.calendarX,
                        message: vm.filter == StaffEventFilter.live
                            ? l10n.staffSelectEventEmptyLive
                            : l10n.staffSelectEventEmpty,
                      )
                    else ...[
                      if (vm.liveEvents.isNotEmpty) ...[
                        _GroupLabel(
                          text: l10n.staffSelectEventGroupLive,
                          isRtl: isRtl,
                        ),
                        ..._cards(context, vm, vm.liveEvents),
                      ],
                      if (vm.upcomingEvents.isNotEmpty) ...[
                        _GroupLabel(
                          text: l10n.staffSelectEventGroupUpcoming,
                          isRtl: isRtl,
                        ),
                        ..._cards(context, vm, vm.upcomingEvents),
                      ],
                    ],

                    if (!vm.isLoading) ...[
                      SizedBox(height: 4.h),
                      StaffInfoCard(message: l10n.staffSelectEventAssignedNote),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _cards(
    BuildContext context,
    StaffSelectEventViewModel vm,
    List<EventModel> events,
  ) {
    return [
      for (final event in events)
        Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: StaffEventCard(
            key: ValueKey(event.id),
            event: event,
            isSelected: event.id == vm.selectedEventId,
            onTap: () => vm.select(context, event),
          ),
        ),
    ];
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;
  final bool isRtl;

  const _GroupLabel({required this.text, required this.isRtl});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h, bottom: 10.h),
      child: Text(
        FwzText.upper(text),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: isRtl ? 0 : 0.9,
          color: context.appColors.ink.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

class _EventsSkeleton extends StatelessWidget {
  const _EventsSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBlock(width: 80, height: 12, borderRadius: 4),
          SizedBox(height: 14.h),
          for (var i = 0; i < 3; i++) ...[
            const ShimmerBlock(
              width: double.infinity,
              height: 103,
              borderRadius: FwzRadius.tile,
            ),
            SizedBox(height: 10.h),
          ],
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  const _MessageState({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(FwzRadius.tile.r),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32.r, color: colors.inkMuted),
          SizedBox(height: 10.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 16.h),
            CustomButton(
              text: actionLabel!,
              shrinkWrap: true,
              height: 40,
              buttonColor: colors.accent,
              textColor: colors.onAccent,
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
