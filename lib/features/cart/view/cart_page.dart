import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/cart/view/widgets/cart_app_bar.dart';
import 'package:fwz/features/cart/view/widgets/cart_discount_progress_banner.dart';
import 'package:fwz/features/cart/view/widgets/cart_empty_view.dart';
import 'package:fwz/features/cart/view/widgets/cart_item_card.dart';
import 'package:fwz/features/cart/view/widgets/cart_limit_banner.dart';
import 'package:fwz/features/cart/view/widgets/cart_order_summary.dart';
import 'package:fwz/features/cart/view/widgets/cart_redeemed_ticket_card.dart';
import 'package:fwz/features/cart/view/widgets/cart_redemption_section.dart';
import 'package:fwz/features/cart/view/widgets/cart_shimmer.dart';
import 'package:fwz/features/cart/view_model/cart_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CartViewModel(),
      child: const _CartView(),
    );
  }
}

class _CartView extends StatefulWidget {
  const _CartView();

  @override
  State<_CartView> createState() => _CartViewState();
}

class _CartViewState extends State<_CartView> {
  bool _cartViewedLogged = false;

  @override
  void initState() {
    super.initState();
    _cartViewedLogged = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CartProvider.instance.load(force: true);
    });
  }

  Future<void> _onRefresh() => CartProvider.instance.load(force: true);

  @override
  Widget build(BuildContext context) {
    context.watch<CartProvider>();
    final vm = context.watch<CartViewModel>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: AppSafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              CartAppBar(title: l10n.cartTitle),
              SizedBox(height: 24.h),
              Expanded(child: _buildBody(context, vm, l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CartViewModel vm,
    AppLocalizations l10n,
  ) {
    if (vm.isLoading) return const _CartFullShimmer();

    if (!_cartViewedLogged) {
      _cartViewedLogged = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) vm.logCartViewed();
      });
    }

    if (vm.isEmpty) {
      // Redemption pinned to the bottom: SizedBox gives Expanded a bounded
      // height (LayoutBuilder must stay outside the scroll view).
      return LayoutBuilder(
        builder: (context, constraints) {
          return FwzRefreshWrapper(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: SizedBox(
                height: constraints.maxHeight,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(child: CartEmptyView()),
                      CartRedemptionSection(vm: vm),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return FwzRefreshWrapper(
      onRefresh: _onRefresh,
      child: _CartContent(vm: vm, l10n: l10n),
    );
  }
}

// Full-page shimmer
class _CartFullShimmer extends StatelessWidget {
  const _CartFullShimmer();

  @override
  Widget build(BuildContext context) {
    final base = context.eventColors.shimmerBase;
    final highlight = context.eventColors.shimmerHighlight;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      // Small fixed gap; the outer AppSafeArea owns the bottom inset.
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 80.w,
              height: 14.h,
              decoration: BoxDecoration(
                color: context.eventColors.shimmerBase,
                borderRadius: context.eventRadii.sm,
              ),
            ),
            SizedBox(height: 10.h),
            ...List.generate(
              3,
              (i) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: const CartItemShimmer(),
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              height: 88.h,
              decoration: BoxDecoration(
                color: context.eventColors.shimmerBase,
                borderRadius: context.eventRadii.xl,
                border: Border.all(color: context.eventColors.borderDefault, width: 1),
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              height: 220.h,
              decoration: BoxDecoration(
                color: context.eventColors.shimmerBase,
                borderRadius: context.eventRadii.xl,
                border: Border.all(color: context.eventColors.borderDefault, width: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Filled cart content
class _CartContent extends StatelessWidget {
  final CartViewModel vm;
  final AppLocalizations l10n;

  const _CartContent({required this.vm, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final items = vm.cart.items;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      // Small fixed gap; the outer AppSafeArea owns the bottom inset.
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Regular items box, skipped when the cart only holds redeemed items
          if (items.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border.all(color: context.eventColors.borderDefault, width: 1),
                borderRadius: context.eventRadii.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cartItemsLabel(vm.cart.itemCount),
                    style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
                  ),
                  SizedBox(height: 8.h),

                  if (vm.accumulativeProgress != null) ...[
                    // Discount progress, shown from the first eligible item
                    CartDiscountProgressBanner(info: vm.accumulativeProgress!),
                    SizedBox(height: 8.h),
                  ],

                  // Cart limit error banner
                  if (vm.addError != null) ...[
                    CartLimitBanner(
                      onDismiss: vm.clearAddError,
                      onCheckOut: () {
                        vm.clearAddError();
                        // CartOrderSummary owns its own checkout trigger.
                        // Scroll down to the summary; no direct call needed.
                      },
                    ),
                    SizedBox(height: 8.h),
                  ],

                  ...items.map(
                    (item) => Padding(
                      key: ValueKey(item.purchasableId),
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: CartItemCard(
                        key: ValueKey(item.purchasableId),
                        item: item,
                        vm: vm,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Redeemed tickets section
          if (vm.redeemedItems.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              l10n.cartRedeemedSectionLabel(vm.redeemedItems.length),
              style: context.eventText.style(EventTextKind.labelLg).copyWith(color: context.eventColors.textTertiary),
            ),
            SizedBox(height: 8.h),
            ...vm.redeemedItems.map(
              (item) => Padding(
                key: ValueKey('redeemed_${item.cartItemId}'),
                padding: EdgeInsets.only(bottom: 8.h),
                child: CartRedeemedTicketCard(
                  key: ValueKey('redeemed_${item.cartItemId}'),
                  item: item,
                  vm: vm,
                ),
              ),
            ),
          ],

          SizedBox(height: 8.h),
          CartRedemptionSection(vm: vm),
          SizedBox(height: 16.h),
          // CartOrderSummary is StatefulWidget — owns PaymentSdkViewModel.
          CartOrderSummary(vm: vm),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}
