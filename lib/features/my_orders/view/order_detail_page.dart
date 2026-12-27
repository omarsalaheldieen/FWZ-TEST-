import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/event_location.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/features/my_orders/view/widgets/order_detail_content.dart';
import 'package:fwz/features/my_orders/view/widgets/order_detail_shimmer.dart';
import 'package:fwz/features/my_orders/view/widgets/orders_message.dart';
import 'package:fwz/features/my_orders/view_model/my_order_detail_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Order detail page for the orderId passed as the route extra. Colours
/// follow the open theme (FWZ or the event's).
class OrderDetailPage extends StatefulWidget {
  final String orderId;
  const OrderDetailPage({super.key, required this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late final MyOrderDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MyOrderDetailViewModel(orderId: widget.orderId);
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
      child: const _OrderDetailView(),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyOrderDetailViewModel>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.eventColorOr((p) => p.bgCanvas, fwz: () => context.appColors.background),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(title: l10n.orderDetails),
            Expanded(child: _buildBody(context, vm)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, MyOrderDetailViewModel vm) {
    if (vm.isLoading) return const OrderDetailShimmer();
    if (vm.hasData && vm.order != null) {
      return OrderDetailContent(order: vm.order!);
    }

    final c = context.appColors;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
      child: Column(
        children: [
          OrdersMessage(
            icon: PhosphorIconsBold.warningCircle,
            tone: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger),
            title: AppLocalizations.of(context)!.orderLoadErrorTitle,
            message: vm.errorMessage,
            retryLabel: AppLocalizations.of(context)!.commonRetry,
            onRetry: vm.retry,
          ),
          SizedBox(height: 16.h),
          GestureDetector(
            onTap: () => context.go(currentEventLocation()),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.all(8.r),
              child: Text(
                appButtonLabel(
                  context,
                  AppLocalizations.of(context)!.commonGoToHome,
                ),
                style: appButtonTextStyle(context, color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
