import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/common/sheets/action_error_sheet.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/permission_keys.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/score/score_admin_user_list_model.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/features/score_admin/view/score_admin_navigation.dart';
import 'package:fwz/features/score_admin/view/score_admin_scan_page.dart';
import 'package:fwz/features/score_admin/view/widgets/score_admin_no_event_view.dart';
import 'package:fwz/features/score_admin/view/widgets/score_admin_user_row.dart';
import 'package:fwz/features/score_admin/view/widgets/score_admin_users_search_bar.dart';
import 'package:fwz/features/score_admin/view/widgets/score_result_sheet.dart';
import 'package:fwz/features/score_admin/view_model/score_admin_users_view_model.dart';
import 'package:fwz/features/score_admin/view_model/score_admin_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Score Admin entry: a searchable user table (GET /users) that scores by
/// username on tap, plus a Scan pill for the camera flow.
class ScoreAdminUsersPage extends StatelessWidget {
  const ScoreAdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final canAdjust = user?.hasPermission(PermissionKeys.scoreAdjust) ?? false;

    if (!canAdjust) {
      return const _NotAuthorizedView();
    }

    final eventId = context.watch<StaffEventProvider>().eventId;
    if (eventId == null) {
      return const ScoreAdminNoEventView();
    }

    return MultiProvider(
      key: ValueKey(eventId),
      providers: [
        ChangeNotifierProvider<ScoreAdminUsersViewModel>(
          create: (_) => ScoreAdminUsersViewModel(),
        ),
        ChangeNotifierProvider<ScoreAdminViewModel>(
          create: (_) => ScoreAdminViewModel(eventId: eventId),
        ),
      ],
      child: const _ScoreAdminUsersView(),
    );
  }
}

class _ScoreAdminUsersView extends StatefulWidget {
  const _ScoreAdminUsersView();

  @override
  State<_ScoreAdminUsersView> createState() => _ScoreAdminUsersViewState();
}

class _ScoreAdminUsersViewState extends State<_ScoreAdminUsersView> {
  final _scrollController = ScrollController();

  /// Id of the row being scored, so only that row shows loading.
  String? _loadingUserId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200.h;
    if (_scrollController.position.pixels >= threshold) {
      context.read<ScoreAdminUsersViewModel>().loadMore();
    }
  }

  Future<void> _openScanner(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(scoreAdminNormalPageRoute<void>(const ScoreAdminScanPage()));
  }

  Future<void> _onTapUser(
    BuildContext context,
    ScoreAdminUserListItemModel user,
  ) async {
    final vm = context.read<ScoreAdminViewModel>();
    // One scan at a time (one shared VM); _loadingUserId picks the row
    if (_loadingUserId != null || vm.isScanning || vm.isShowingResult) {
      return;
    }

    setState(() => _loadingUserId = user.id);
    await vm.submitScan(username: user.username);
    if (!context.mounted) return;
    await _handleScanResult(context, vm);
    if (!context.mounted) return;
    setState(() => _loadingUserId = null);
  }

  Future<void> _handleScanResult(
    BuildContext context,
    ScoreAdminViewModel vm,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    if (vm.scanError != null) {
      final message = AppErrorMapper.map(vm.scanError!, context);
      await showActionErrorSheet(
        context,
        accentColor: context.appColors.danger,
        icon: PhosphorIconsBold.warningCircle,
        title: l10n.scanResultFailureTitle,
        subtitle: message,
      );
      vm.resetForNextScan();
      return;
    }

    if (vm.result == null) return;

    await showScoreResultSheet(context, vm: vm);
    if (!context.mounted) return;
    vm.resetForNextScan();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final usersVm = context.watch<ScoreAdminUsersViewModel>();

    return Scaffold(
      backgroundColor: context.appColors.background,
      // Tapping empty space closes the keyboard
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: AppSafeArea(
          top: true,
          child: Column(
            children: [
              _TopBar(
                title: l10n.scoreAdminUsersTitle,
                scanLabel: l10n.scoreAdminUsersScanCta,
                onScan: () => _openScanner(context),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                child: ScoreAdminUsersSearchBar(
                  isSearching: usersVm.isSearching,
                  onSearch: usersVm.search,
                ),
              ),
              if (!usersVm.isLoading &&
                  usersVm.loadError == null &&
                  usersVm.users.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
                  child: ScoreAdminUserTableHeader(
                    usernameLabel: l10n.scoreAdminUsersColumnUsername,
                    nameLabel: l10n.scoreAdminUsersColumnName,
                  ),
                ),
              Expanded(
                child: _UsersBody(
                  vm: usersVm,
                  loadingUserId: _loadingUserId,
                  onTapUser: (u) => _onTapUser(context, u),
                  // The ListView needs this controller for load-more to fire
                  scrollController: _scrollController,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UsersBody extends StatelessWidget {
  final ScoreAdminUsersViewModel vm;
  final String? loadingUserId;
  final ValueChanged<ScoreAdminUserListItemModel> onTapUser;
  final ScrollController scrollController;

  const _UsersBody({
    required this.vm,
    required this.loadingUserId,
    required this.onTapUser,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (vm.isLoading) return const _UsersListShimmer();

    if (vm.loadError != null && vm.users.isEmpty) {
      return _CenteredMessage(
        message: l10n.scoreAdminUsersLoadFailed,
        onRetry: vm.loadInitial,
      );
    }

    if (vm.users.isEmpty) {
      return _CenteredMessage(message: l10n.scoreAdminUsersEmpty);
    }

    return FwzRefreshWrapper(
      onRefresh: vm.loadInitial,
      color: Theme.of(context).colorScheme.primary,
      child: ListView(
        controller: scrollController,
        physics: const ClampingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 16.h),
        children: [
          for (final u in vm.users) ...[
            ScoreAdminUserRow(
              user: u,
              isLoading: loadingUserId == u.id,
              onTap: () => onTapUser(u),
            ),
            SizedBox(height: 8.h),
          ],
          // Load-more spinner
          if (vm.isLoadingMore)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Center(
                child: FwzSpinner(
                  size: 28.r,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UsersListShimmer extends StatelessWidget {
  const _UsersListShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < 8; i++) ...[
            ShimmerBox(width: double.infinity, height: 54.h, borderRadius: 14),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const _CenteredMessage({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = context.appColors.ink;
    final accent = Theme.of(context).colorScheme.primary;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: textColor),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 12.h),
              TextButton(
                onPressed: onRetry,
                child: Text(l10n.back, style: TextStyle(color: accent)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Back button, title and the Scan pill (the raffle draw detail page's
/// pill shape).
class _TopBar extends StatelessWidget {
  final String title;
  final String scanLabel;
  final VoidCallback onScan;
  const _TopBar({
    required this.title,
    required this.scanLabel,
    required this.onScan,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = context.appColors.border;
    final iconColor = context.appColors.ink;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: Icon(
                PhosphorIconsBold.arrowLeft,
                size: 18.r,
                color: iconColor,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: iconColor,
              ),
            ),
          ),
          GestureDetector(
            onTap: onScan,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 36.h,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20.r,
                    height: 20.r,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        PhosphorIconsBold.qrCode,
                        size: 12.r,
                        color: context.appColors.ink,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    scanLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: context.appColors.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Defensive fallback without the permission (the router guard should
/// prevent this).
class _NotAuthorizedView extends StatelessWidget {
  const _NotAuthorizedView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                PhosphorIconsBold.lockKey,
                size: 48.r,
                color: context.appColors.danger,
              ),
              SizedBox(height: 16.h),
              Text(
                l10n.errorNotAuthorized,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 24.h),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
