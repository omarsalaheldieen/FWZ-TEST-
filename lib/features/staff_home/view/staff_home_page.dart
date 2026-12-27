import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/theme_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_scope.dart';
import 'package:fwz/features/staff_home/view/widgets/staff_current_event_card.dart';
import 'package:fwz/features/staff_home/view/widgets/staff_job_card.dart';
import 'package:fwz/features/staff_home/view/widgets/staff_top_bar.dart';
import 'package:fwz/features/staff_home/view_model/staff_home_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff landing page (instead of Home once /me has permissions): top bar,
/// the event being managed (with Switch) and the permitted job cards.
class StaffHomePage extends StatelessWidget {
  const StaffHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StaffHomeViewModel>(
      create: (ctx) => StaffHomeViewModel(
        appState: ctx.read<AppStateProvider>(),
        userProvider: ctx.read<UserProvider>(),
        themeProvider: ctx.read<ThemeProvider>(),
      ),
      child: const AppThemeScope(
        theme: AppThemeChoice.fwz(),
        child: _StaffHomeView(),
      ),
    );
  }
}

class _StaffHomeView extends StatelessWidget {
  const _StaffHomeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<StaffHomeViewModel>();

    // Fallbacks behind the router redirect: non-staff go Home; staff whose
    // stored event was dropped pick again.
    if (!vm.isStaff || !vm.hasEvent) {
      final target = vm.isStaff ? AppRoutes.staffSelectEvent : AppRoutes.home;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(target);
      });
      return Scaffold(backgroundColor: colors.background);
    }

    final jobs = vm.jobs(l10n);

    return Scaffold(
      backgroundColor: colors.background,
      body: AppSafeArea(
        child: Column(
          children: [
            const StaffTopBar(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                children: [
                  StaffCurrentEventCard(
                    event: vm.event,
                    onSwitch: () => vm.onSwitchEvent(context),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    l10n.staffHomeJobsLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.inkMuted,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  if (jobs.isEmpty)
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 450),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return Opacity(
                                opacity: value,
                                child: Transform.scale(
                                  scale: 0.6 + (0.4 * value),
                                  child: child,
                                ),
                              );
                            },
                            child: Icon(
                              PhosphorIconsBold.briefcase,
                              size: 32.r,
                              color: colors.inkMuted,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            l10n.staffHomeNoJobsAssigned,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (var i = 0; i < jobs.length; i++) ...[
                      StaffJobCard(action: jobs[i], index: i),
                      SizedBox(height: 12.h),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
