import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/features/activations/view/activation_detail_sheet.dart';
import 'package:fwz/features/my_tickets/model/my_tickets_args.dart';
import 'package:fwz/features/notifications/model/notification_card_model.dart';
import 'package:fwz/features/notifications/view/widgets/notif_empty_state.dart';
import 'package:fwz/features/notifications/view/widgets/notif_shimmer_item.dart';
import 'package:fwz/features/notifications/view/widgets/notif_top_bar.dart';
import 'package:fwz/features/notifications/view/widgets/notification_card_widget.dart';
import 'package:fwz/features/notifications/view_model/notifications_view_model.dart';
import 'package:fwz/features/raffles/view/raffle_detail_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Notifications list with pull-to-refresh; tapping a card marks it read and
/// opens its target (order, tickets, activation or raffle).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationsViewModel(NotificationProvider.instance),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  @override
  void initState() {
    super.initState();
    // Load on first open; later loads are idempotent
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsViewModel>().load();
    });
  }

  Future<void> _onRefresh() async {
    await context.read<NotificationsViewModel>().load();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationsViewModel>();
    final theme = Theme.of(context);

    // Card colours come from the open theme; a synchronous map, no setState.
    vm.buildCards(context.appColors);

    return Scaffold(
      backgroundColor: context.eventColorOr((p) => p.bgCanvas, fwz: () => theme.scaffoldBackgroundColor),
      body: AppSafeArea(
        child: Column(
          children: [
            // Top bar
            Consumer<NotificationsViewModel>(
              builder: (_, vm, _) => NotifTopBar(
                onMarkAllRead: () => vm.onMarkAllRead(context),
                isMarkingAll: vm.isMarkingAll,
                hasUnread: vm.unreadCount > 0,
              ),
            ),

            // Body
            Expanded(child: _buildBody(vm)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(NotificationsViewModel vm) {
    // Shimmer (initial load)
    if (vm.isLoading && vm.cards.isEmpty) {
      return _ShimmerList();
    }

    // Empty state
    if (!vm.isLoading && vm.cards.isEmpty) {
      return FwzRefreshWrapper(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          children: [
            SizedBox(height: 20.h),
            const NotifEmptyState(),
          ],
        ),
      );
    }

    // Today / Earlier groups, each a label followed by its cards.
    final l10n = AppLocalizations.of(context)!;
    final today = vm.cards.where((c) => c.isToday).toList();
    final earlier = vm.cards.where((c) => !c.isToday).toList();
    final rows = <Object>[
      if (today.isNotEmpty) l10n.notificationsToday,
      ...today,
      if (earlier.isNotEmpty) l10n.notificationsEarlier,
      ...earlier,
    ];

    // Notification list with pull-to-refresh
    return FwzRefreshWrapper(
      onRefresh: _onRefresh,
      child: ListView.separated(
        physics: const ClampingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        // The list owns vertical spacing (cards have horizontal margin only).
        padding: EdgeInsets.only(top: 20.h, bottom: 20.h),
        itemCount: rows.length,
        separatorBuilder: (_, index) =>
            SizedBox(height: rows[index + 1] is String ? 20.h : 12.h),
        itemBuilder: (context, index) {
          final row = rows[index];
          if (row is String) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _GroupLabel(row),
            );
          }
          final cardModel = row as NotificationCardModel;

          // Marks read, then opens the card's target (at most one is set);
          // untargeted types only mark read. Shared by the card tap and
          // every "View ..." button.
          void handleTap() {
            vm.onTapNotification(cardModel.id);
            if (cardModel.orderId != null) {
              context.push(AppRoutes.orderDetail, extra: cardModel.orderId);
            } else if (cardModel.hasTicketTarget) {
              context.push(AppRoutes.myTickets, extra: const MyTicketsArgs());
            } else if (cardModel.activationId != null) {
              ActivationDetailSheet.show(
                context,
                activationId: cardModel.activationId!,
              );
            } else if (cardModel.raffleId != null) {
              RaffleDetailSheet.show(context, raffleId: cardModel.raffleId!);
            }
          }

          return NotificationCardWidget(
            model: cardModel,
            onTap: handleTap,
            onViewOrder: cardModel.orderId == null ? null : handleTap,
            // No ticket id: there's no per-ticket deep link yet
            onViewTicket: cardModel.hasTicketTarget ? handleTap : null,
            onViewActivation: cardModel.activationId == null ? null : handleTap,
            onViewRaffle: cardModel.raffleId == null ? null : handleTap,
          );
        },
      ),
    );
  }
}

class _ShimmerList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      // Same spacing as the real list, so nothing shifts on load.
      padding: EdgeInsets.only(top: 20.h, bottom: 20.h),
      itemCount: 7,
      separatorBuilder: (_, _) => SizedBox(height: 12.h),
      itemBuilder: (_, _) => const NotifShimmerItem(),
    );
  }
}

/// Uppercase tracked group label.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      label.toUpperCase(),
      style: context.eventText.or(EventTextKind.buttonSm, fwz: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 11.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: isRtl ? 0 : 1.5,
        height: 1.3,
        color: context.eventColorOr((p) => p.textTertiary, fwz: () => context.appColors.hint),
      ))?.copyWith(color: context.eventColorOr((p) => p.textTertiary, fwz: () => context.appColors.hint)),
    );
  }
}
