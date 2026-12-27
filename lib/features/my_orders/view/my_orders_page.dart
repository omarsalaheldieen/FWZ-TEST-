import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/data/models/order/order_model.dart';
import 'package:fwz/features/my_orders/model/order_card_model.dart';
import 'package:fwz/features/my_orders/view/widgets/order_card.dart';
import 'package:fwz/features/my_orders/view/widgets/orders_message.dart';
import 'package:fwz/features/my_orders/view/widgets/orders_shimmer.dart';
import 'package:fwz/features/my_orders/view_model/my_orders_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Order history: date-grouped order cards with shimmer, empty and error
/// states, in the open theme.
class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  late final MyOrdersViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MyOrdersViewModel();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: const _MyOrdersView(),
    );
  }
}

class _MyOrdersView extends StatelessWidget {
  const _MyOrdersView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyOrdersViewModel>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.eventColorOr((p) => p.bgCanvas, fwz: () => context.appColors.background),
      body: SafeArea(
        bottom: false, // ListView owns the bottom inset
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(title: l10n.profileOrders),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: _buildContent(context, vm),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MyOrdersViewModel vm) {
    if (vm.isLoading) return const OrdersShimmer();

    final bottomPad = AppSafeArea.bottomInset(context);

    if (vm.hasError) {
      return Padding(
        padding: EdgeInsets.only(top: 24.h, bottom: bottomPad),
        child: Align(
          alignment: Alignment.topCenter,
          child: OrdersMessage(
            icon: PhosphorIconsBold.warningCircle,
            tone: context.eventColorOr((p) => p.statusDangerFg, fwz: () => context.appColors.danger),
            title: AppLocalizations.of(context)!.ordersLoadErrorTitle,
            message: vm.errorMessage,
            retryLabel: AppLocalizations.of(context)!.commonRetry,
            onRetry: vm.load,
          ),
        ),
      );
    }

    final orders = vm.filteredOrders;
    if (orders.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 24.h, bottom: bottomPad),
        child: Align(
          alignment: Alignment.topCenter,
          child: OrdersMessage(
            icon: PhosphorIconsFill.receipt,
            title: AppLocalizations.of(context)!.ordersEmptyTitle,
            message: AppLocalizations.of(context)!.ordersEmptyBody,
          ),
        ),
      );
    }

    return _OrdersGroupedList(orders: orders);
  }
}

// Grouped list: today, this week, this month, earlier (by placedAt)
class _OrdersGroupedList extends StatelessWidget {
  final List<OrderSummaryModel> orders;

  const _OrdersGroupedList({required this.orders});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = _groupOrders(l10n, orders);

    return ListView.builder(
      padding: EdgeInsets.only(
        top: 24.h,
        bottom: AppSafeArea.bottomInset(context) + 32.h,
      ),
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      itemCount: groups.length,
      itemBuilder: (context, i) {
        final group = groups[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 10.h, top: i == 0 ? 0 : 20.h),
              child: _GroupLabel(group.label),
            ),
            ...group.orders.asMap().entries.map((entry) {
              final order = OrderCardModel.from(entry.value, l10n.localeName);
              return Padding(
                key: ValueKey(order.id),
                padding: EdgeInsets.only(
                  bottom: entry.key < group.orders.length - 1 ? 10.h : 0,
                ),
                child: OrderCard(
                  order: order,
                  onTap: () =>
                      context.push(AppRoutes.orderDetail, extra: order.id),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  List<_OrderGroup> _groupOrders(
    AppLocalizations l10n,
    List<OrderSummaryModel> orders,
  ) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = todayStart.subtract(
      Duration(days: todayStart.weekday - 1),
    );
    final monthStart = DateTime(now.year, now.month, 1);

    final today = <OrderSummaryModel>[];
    final thisWeek = <OrderSummaryModel>[];
    final thisMonth = <OrderSummaryModel>[];
    final earlier = <OrderSummaryModel>[];

    for (final o in orders) {
      DateTime? dt;
      try {
        dt = DateTime.parse(o.placedAt).toLocal();
      } catch (_) {}

      if (dt == null) {
        earlier.add(o);
      } else if (!dt.isBefore(todayStart)) {
        today.add(o);
      } else if (!dt.isBefore(weekStart)) {
        thisWeek.add(o);
      } else if (!dt.isBefore(monthStart)) {
        thisMonth.add(o);
      } else {
        earlier.add(o);
      }
    }

    return [
      if (today.isNotEmpty) _OrderGroup(l10n.ordersGroupToday, today),
      if (thisWeek.isNotEmpty) _OrderGroup(l10n.ordersGroupThisWeek, thisWeek),
      if (thisMonth.isNotEmpty)
        _OrderGroup(l10n.ordersGroupThisMonth, thisMonth),
      if (earlier.isNotEmpty) _OrderGroup(l10n.ordersGroupEarlier, earlier),
    ];
  }
}

class _OrderGroup {
  final String label;
  final List<OrderSummaryModel> orders;
  const _OrderGroup(this.label, this.orders);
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
