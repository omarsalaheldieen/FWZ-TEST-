import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/devices/devices_view_model.dart';
import 'package:fwz/features/settings/devices/view/widgets/devices_active_sessions_card.dart';
import 'package:fwz/features/settings/devices/view/widgets/devices_revoke_all_button.dart';
import 'package:fwz/features/settings/devices/view/widgets/devices_security_banner.dart';
import 'package:fwz/features/settings/devices/view/widgets/devices_session_card.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Devices: active sessions with per-session revoke, plus Revoke All (confirm
/// dialog, then sign-out).
class DevicesPage extends StatelessWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) =>
          DevicesViewModel(appState: ctx.read<AppStateProvider>())
            ..loadSessions(),
      child: const _DevicesView(),
    );
  }
}

/// Back button, title and subtitle above the state body.
class _DevicesView extends StatelessWidget {
  const _DevicesView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DevicesViewModel>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.eventColorOr((p) => p.bgCanvas, fwz: () => context.appColors.background),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(
              title: l10n.devicesTitle,
              subtitle: l10n.devicesSubtitle,
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: _DevicesBody(vm: vm, l10n: l10n),
            ),
          ],
        ),
      ),
    );
  }
}

/// Switches between the loading, error and loaded states.
class _DevicesBody extends StatelessWidget {
  final DevicesViewModel vm;
  final AppLocalizations l10n;

  const _DevicesBody({required this.vm, required this.l10n});

  @override
  Widget build(BuildContext context) {
    if (vm.state == DevicesState.loading) return const _LoadingState();
    if (vm.state == DevicesState.error) {
      return _ErrorState(
        message: vm.errorMessage ?? l10n.devicesLoadError,
        retryLabel: l10n.devicesRetry,
        onRetry: vm.retry,
      );
    }
    return _LoadedState(vm: vm, l10n: l10n);
  }
}

/// Centered spinner.
class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => context.appColors.accent)),
    );
  }
}

/// Error panel with a Retry action.
class _ErrorState extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 24.h),
          decoration: BoxDecoration(
            color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
            borderRadius: BorderRadius.circular(appPanelRadius(context).r),
            border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.r,
                height: 56.r,
                decoration: BoxDecoration(
                  color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger).withValues(alpha: 0.14),
                  borderRadius: context.eventRadii.or(EventRadiusToken.xxl, fwz: 16),
                  border: Border.all(color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger).withValues(alpha: 0.4)),
                ),
                child: Center(
                  child: PhosphorIcon(
                    PhosphorIconsBold.wifiSlash,
                    size: 26.r,
                    color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  height: 1.45,
                  color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
                ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
              ),
              SizedBox(height: 20.h),
              GestureDetector(
                onTap: onRetry,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: double.infinity,
                  height: 48.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
                    borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
                    border: Border.all(color: context.eventColorOr((p) => p.borderStrong, fwz: () => c.borderStrong)),
                  ),
                  child: Text(
                    appButtonLabel(context, retryLabel),
                    style: appButtonTextStyle(context, color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Security banner, session count, session cards and Revoke All.
class _LoadedState extends StatelessWidget {
  final DevicesViewModel vm;
  final AppLocalizations l10n;

  const _LoadedState({required this.vm, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            children: [
              const DevicesSecurityBanner(),
              SizedBox(height: 16.h),
              DevicesActiveSessionsCard(sessionCount: vm.sessions.length),
              SizedBox(height: 20.h),
              ...vm.sessions.map(
                (session) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: DevicesSessionCard(
                    session: session,
                    isRevoking: vm.isRevoking(session.id),
                    onRevoke: () => vm.revokeSession(session.id, context),
                  ),
                ),
              ),
              SizedBox(height: 4.h),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
          child: DevicesRevokeAllButton(
            label: l10n.devicesRevokeAll,
            isLoading: vm.isRevokingAll,
            isEnabled: !vm.isRevokingAll && vm.sessions.isNotEmpty,
            onTap: () => _showRevokeAllDialog(context),
          ),
        ),
      ],
    );
  }

  Future<void> _showRevokeAllDialog(BuildContext context) async {
    final theme = Theme.of(context);
    final c = context.appColors;
    final subTextColor = context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.eventColorOr((p) => p.bgSurface, fwz: () => c.surface),
        title: Text(
          l10n.devicesRevokeAll,
          style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          )),
        ),
        content: Text(
          l10n.devicesRevokeAllConfirm,
          style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(color: subTextColor))?.copyWith(color: subTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              l10n.devicesCancel,
              style: context.eventText.or(EventTextKind.buttonLg, fwz: TextStyle(color: subTextColor)).copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => subTextColor)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.devicesRevokeAll,
              style: context.eventText.or(EventTextKind.buttonMd, fwz: TextStyle(color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger), fontWeight: FontWeight.w700)).copyWith(color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger)),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) vm.revokeAllSessions(context);
  }
}
