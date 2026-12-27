import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/data/models/cart/cart_api_model.dart';
import 'package:fwz/data/repositories/cart_repository.dart';
import 'package:fwz/features/cart/model/cart_model.dart';
import 'package:material_ui/material_ui.dart';

CartAccumulativeDiscountInfo _toAccumulativeProgressInfo(
  CartAccumulativeProgressModel m,
) => CartAccumulativeDiscountInfo(
  eligibleItemCount: m.eligibleItemCount,
  targetTicketCount: m.targetTicketCount,
  maxDiscountPercentage: m.maxDiscountPercentage,
  currentPercentage: m.currentPercentage,
  nextPercentage: m.nextPercentage,
);

class CartProvider extends ChangeNotifier {
  CartProvider._();
  static final CartProvider instance = CartProvider._();

  final CartRepository _controller = CartRepository.instance;

  CartModel _cart = CartModel.empty();
  bool _isLoading = false;
  bool _hasError = false;
  bool _loaded = false;

  List<CartRedeemedItemModel> _serverRedeemedItems = const [];
  String _serverSubtotal = '0';
  String _serverTotal = '0';
  String _serverDiscountTotal = '0';
  String _serverActiveTicketDiscountTotal = '0';
  String _serverRedemptionCodeDiscountTotal = '0';
  String _serverAccumulativeDiscountTotal = '0';
  CartAccumulativeDiscountInfo? _serverAccumulativeProgress;
  String _serverCurrency = 'EGP';

  final Set<String> _addingIds = {};
  final Set<String> _removingIds = {};

  bool isAdding(String purchasableId) => _addingIds.contains(purchasableId);
  bool isRemoving(String purchasableId) => _removingIds.contains(purchasableId);
  bool isBusy(String purchasableId) =>
      _addingIds.contains(purchasableId) ||
      _removingIds.contains(purchasableId);

  CartModel get cart => _cart;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  bool get isEmpty => _cart.isEmpty;
  int get cartCount => _cart.itemCount;

  bool isInCart(String purchasableId) =>
      _groupByPurchasableId.containsKey(purchasableId);

  String? cartItemId(String purchasableId) =>
      _groupByPurchasableId[purchasableId]?.cartItemId;

  int quantityInCart(String purchasableId) =>
      _groupByPurchasableId[purchasableId]?.quantity ?? 0;

  final Map<String, CartItemModel> _groupByPurchasableId = {};

  /// purchasableId -> error code, for items flagged by a failed checkout.
  /// Cleared when the item leaves the cart, or on clear().
  final Map<String, String> _unavailableReasons = {};

  /// True when any cart item is invalid (checkout-flagged or server-reported).
  bool get hasUnavailableItems => _cart.items.any((item) => item.invalid);

  // Load
  Future<void> load({bool force = false}) async {
    if ((_loaded || _isLoading) && !force) return;

    _isLoading = true;
    _hasError = false;

    _unavailableReasons.clear();

    notifyListeners();

    try {
      final api = await _controller.getCart();
      _applyApiResponse(api);
      _loaded = true;
    } catch (_) {
      _hasError = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add one unit
  /// [error] is non-null only when the server rejected the add.
  Future<({bool success, AppError? error})> addItem({
    required CartPurchasableType purchasableType,
    required String purchasableId,
  }) async {
    if (_addingIds.contains(purchasableId)) {
      return (success: false, error: null);
    }

    _optimisticIncrement(purchasableId);
    _addingIds.add(purchasableId);
    notifyListeners();

    bool success = false;
    AppError? addError;

    try {
      await _controller.addItem(
        AddToCartRequest(
          purchasableType: purchasableType,
          purchasableId: purchasableId,
        ),
      );
      success = true;
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        addError = inner;
      }
    } catch (_) {
      // unknown error — addError stays null, success stays false
    }

    // Always re-sync from server to reconcile optimistic state
    try {
      final api = await _controller.getCart();
      _applyApiResponse(api);
      _loaded = true;
    } catch (_) {}

    _addingIds.remove(purchasableId);
    notifyListeners();
    return (success: success, error: addError);
  }

  // Remove one unit
  Future<bool> removeItem(String purchasableId) async {
    if (_removingIds.contains(purchasableId)) return false;

    final realId = _realCartItemId(purchasableId);
    if (realId == null) return false;

    _optimisticDecrement(purchasableId);
    _removingIds.add(purchasableId);
    notifyListeners();

    bool success = false;
    try {
      await _controller.removeItem(realId);
      success = true;
    } catch (_) {}

    try {
      final api = await _controller.getCart();
      _applyApiResponse(api);
      _loaded = true;
    } catch (_) {}

    _removingIds.remove(purchasableId);
    notifyListeners();
    return success;
  }

  Future<bool> removeOneByPurchasableId(String purchasableId) =>
      removeItem(purchasableId);

  // Mark item unavailable
  /// Flags [purchasableId] as unavailable after a failed POST /checkout.
  void markItemUnavailable(String purchasableId, String reasonCode) {
    final group = _groupByPurchasableId[purchasableId];
    if (group == null) return;

    _unavailableReasons[purchasableId] = reasonCode;
    _groupByPurchasableId[purchasableId] = _applyUnavailableFlag(
      group,
      reasonCode,
    );
    _rebuildCartFromGroups(useServerSubtotal: true);
    notifyListeners();
  }

  /// UNPROCESSABLE_CONTENT (ticket gone) becomes the unavailable placeholder;
  /// any other code just flags the item invalid.
  CartItemModel _applyUnavailableFlag(CartItemModel group, String reasonCode) {
    if (reasonCode == AppErrorCode.unprocessableContent) {
      return group.toUnavailablePlaceholder(invalidReason: reasonCode);
    }
    return group.copyWith(invalid: true, invalidReason: reasonCode);
  }

  String? _realCartItemId(String purchasableId) {
    final group = _groupByPurchasableId[purchasableId];
    if (group == null) return null;
    for (final id in group.cartItemIds) {
      if (!id.startsWith('optimistic-')) return id;
    }
    return null;
  }

  // Optimistic helpers
  void _optimisticIncrement(String purchasableId) {
    final group = _groupByPurchasableId[purchasableId];
    if (group == null) {
      _groupByPurchasableId[purchasableId] = CartItemModel(
        cartItemId: 'optimistic-$purchasableId',
        cartItemIds: ['optimistic-$purchasableId'],
        purchasableId: purchasableId,
        purchasableType: 'TICKET',
        title: '',
        tierName: '',
        tierIconColor: kTierFallbackHex,
        unitPrice: '0',
        sponsors: [],
      );
    } else {
      final newIds = [
        ...group.cartItemIds,
        'optimistic-${group.cartItemIds.length}',
      ];
      _groupByPurchasableId[purchasableId] = _copyItem(
        group,
        cartItemIds: newIds,
      );
    }
    _rebuildCartFromGroups(useServerSubtotal: false);
  }

  void _optimisticDecrement(String purchasableId) {
    final group = _groupByPurchasableId[purchasableId];
    if (group == null) return;
    if (group.quantity <= 1) {
      _groupByPurchasableId.remove(purchasableId);
      _unavailableReasons.remove(purchasableId);
    } else {
      final newIds = List<String>.from(group.cartItemIds)..removeLast();
      _groupByPurchasableId[purchasableId] = _copyItem(
        group,
        cartItemIds: newIds,
      );
    }
    _rebuildCartFromGroups(useServerSubtotal: false);
  }

  CartItemModel _copyItem(
    CartItemModel src, {
    required List<String> cartItemIds,
  }) => CartItemModel(
    cartItemId: cartItemIds.first,
    cartItemIds: cartItemIds,
    purchasableId: src.purchasableId,
    purchasableType: src.purchasableType,
    title: src.title,
    tierName: src.tierName,
    tierIconColor: src.tierIconColor,
    coverImageUrl: src.coverImageUrl,
    logoUrl: src.logoUrl,
    unitPrice: src.unitPrice,
    finalUnitPrice: src.finalUnitPrice,
    originalUnitPrice: src.originalUnitPrice,
    discountPercentage: src.discountPercentage,
    hasAccumulativeDiscount: src.hasAccumulativeDiscount,
    serverGroupFinalTotal: src.serverGroupFinalTotal,
    redemptionCode: src.redemptionCode,
    sponsors: src.sponsors,
    invalid: src.invalid,
    invalidReason: src.invalidReason,
  );

  // Apply server response
  /// Applies a server cart directly, avoiding an extra GET /cart after
  /// POST/DELETE /cart/codes.
  void applyServerCart(CartApiModel apiCart) {
    _applyApiResponse(apiCart);
    _loaded = true;
    notifyListeners();
  }

  void _applyApiResponse(CartApiModel api) {
    _serverSubtotal = api.subtotal;
    _serverTotal = api.total;
    _serverDiscountTotal = api.discountTotal;
    _serverActiveTicketDiscountTotal = api.activeTicketDiscountTotal;
    _serverRedemptionCodeDiscountTotal = api.redemptionCodeDiscountTotal;
    _serverAccumulativeDiscountTotal = api.accumulativeDiscountTotal;
    _serverAccumulativeProgress = api.accumulativeProgress != null
        ? _toAccumulativeProgressInfo(api.accumulativeProgress!)
        : null;
    _serverCurrency = api.currency.isNotEmpty ? api.currency : 'EGP';

    final Map<String, List<CartItemApiModel>> grouped = {};
    for (final item in api.items) {
      grouped.putIfAbsent(item.purchasableId, () => []).add(item);
    }

    _groupByPurchasableId.clear();

    // Collect redeemed items (individual slots with a code applied).
    final List<CartRedeemedItemModel> redeemedItems = [];

    for (final entry in grouped.entries) {
      final purchasableId = entry.key;
      final apiItems = entry.value;
      final first = apiItems.first;

      if (first.purchasableType != CartPurchasableType.ticket) continue;

      final allIds = apiItems.map((i) => i.id).toList();
      final t = first.ticket;

      if (t != null) {
        // Redeemed slots appear only in the redeemed section, not the list.
        final normalApiItems = apiItems
            .where((i) => i.redemptionCode == null)
            .toList();
        final redeemedApiItems = apiItems
            .where((i) => i.redemptionCode != null)
            .toList();

        for (final i in redeemedApiItems) {
          final rc = i.redemptionCode!;
          redeemedItems.add(
            CartRedeemedItemModel(
              cartItemId: i.id,
              purchasableId: purchasableId,
              title: t.title,
              tierName: t.ticketType?.title ?? '',
              tierIconColor: t.ticketType?.iconColor ?? kTierFallbackHex,
              coverImageUrl: t.coverImage,
              logoUrl: t.logo,
              effectivePrice: t.effectivePrice,
              finalPrice: i.finalPrice,
              redemptionCode: CartItemRedemptionInfo(
                code: rc.code,
                discountPercentage: rc.discountPercentage,
                discountAmount: rc.discountAmount,
              ),
              // Set when the code replaced an owned ticket.
              ownedUpgrade: i.ownedUpgrade != null
                  ? CartOwnedUpgradeInfo(
                      sourceTicketTitle: i.ownedUpgrade!.sourceTicketTitle,
                      sourceTicketType: i.ownedUpgrade!.sourceTicketType,
                      sourceOriginalPrice: i.ownedUpgrade!.sourceOriginalPrice,
                      payable: i.ownedUpgrade!.payable,
                    )
                  : null,
            ),
          );
        }

        if (normalApiItems.isNotEmpty) {
          final normalIds = normalApiItems.map((i) => i.id).toList();
          _groupByPurchasableId[purchasableId] = CartItemModel(
            cartItemId: normalIds.first,
            cartItemIds: normalIds,
            purchasableId: purchasableId,
            purchasableType: 'TICKET',
            title: t.title,
            tierName: t.ticketType?.title ?? '',
            tierIconColor: t.ticketType?.iconColor ?? kTierFallbackHex,
            coverImageUrl: t.coverImage,
            logoUrl: t.logo,
            unitPrice: t.effectivePrice,
            finalUnitPrice: normalApiItems.first.finalPrice,
            // Server total after discounts; frozen during optimistic updates.
            serverGroupFinalTotal: () {
              final sum = normalApiItems.fold<double>(
                0,
                (acc, i) => acc + (double.tryParse(i.finalPrice) ?? 0),
              );
              return formatAmount(sum);
            }(),
            // Always set: accumulative-only discounts need the struck price.
            originalUnitPrice: t.originalPrice,
            discountPercentage: t.activeDiscount?.percentage,
            hasAccumulativeDiscount:
                normalApiItems.first.accumulativeDiscount != null,
            redemptionCode: null,
            sponsors: t.sponsors
                .map(
                  (s) => CartItemSponsor(
                    id: s.id,
                    name: s.name,
                    logoDark: s.logoDark,
                    logoLight: s.logoLight,
                    logoColoredDark: s.logoColoredDark,
                    logoColoredLight: s.logoColoredLight,
                  ),
                )
                .toList(),
            invalid: first.invalid,
            invalidReason: first.invalidReason,
          );
        }
      } else {
        // No `ticket` from the server: show a removable "unavailable" row.
        _groupByPurchasableId[purchasableId] = CartItemModel(
          cartItemId: allIds.first,
          cartItemIds: allIds,
          purchasableId: purchasableId,
          purchasableType: 'TICKET',
          title: '',
          tierName: '',
          tierIconColor: kTierFallbackHex,
          coverImageUrl: null,
          logoUrl: null,
          unitPrice: '0',
          sponsors: const [],
          invalid: true,
          invalidReason: first.invalidReason,
        );
      }
    }

    // Keep checkout-time markers only for items still in the cart.
    _unavailableReasons.removeWhere(
      (purchasableId, _) => !_groupByPurchasableId.containsKey(purchasableId),
    );
    for (final entry in _unavailableReasons.entries) {
      final group = _groupByPurchasableId[entry.key];
      if (group != null) {
        _groupByPurchasableId[entry.key] = _applyUnavailableFlag(
          group,
          entry.value,
        );
      }
    }

    _serverRedeemedItems = redeemedItems;
    _rebuildCartFromGroups(useServerSubtotal: true);
  }

  void _rebuildCartFromGroups({required bool useServerSubtotal}) {
    final items = _groupByPurchasableId.values.toList();

    final String subtotal;
    final String total;
    final String discountTotal;
    final String activeTicketDiscountTotal;
    final String redemptionCodeDiscountTotal;
    final String accumulativeDiscountTotal;
    final CartAccumulativeDiscountInfo? accumulativeProgress;

    if (useServerSubtotal) {
      subtotal = _serverSubtotal;
      total = _serverTotal;
      discountTotal = _serverDiscountTotal;
      activeTicketDiscountTotal = _serverActiveTicketDiscountTotal;
      redemptionCodeDiscountTotal = _serverRedemptionCodeDiscountTotal;
      accumulativeDiscountTotal = _serverAccumulativeDiscountTotal;
      accumulativeProgress = _serverAccumulativeProgress;
    } else if (_loaded) {
      // Optimistic update: keep all server totals frozen together until sync.
      subtotal = _serverSubtotal;
      total = _serverTotal;
      discountTotal = _serverDiscountTotal;
      activeTicketDiscountTotal = _serverActiveTicketDiscountTotal;
      redemptionCodeDiscountTotal = _serverRedemptionCodeDiscountTotal;
      accumulativeDiscountTotal = _serverAccumulativeDiscountTotal;
      accumulativeProgress = _serverAccumulativeProgress;
    } else {
      // Never synced yet: estimate from local prices, no discounts.
      final v = items.fold<double>(0, (sum, i) => sum + i.totalPriceValue);
      subtotal = formatAmount(v);
      total = subtotal;
      discountTotal = '0';
      activeTicketDiscountTotal = '0';
      redemptionCodeDiscountTotal = '0';
      accumulativeDiscountTotal = '0';
      accumulativeProgress = null;
    }

    _cart = CartModel(
      items: items,
      redeemedItems: _serverRedeemedItems,
      subtotal: subtotal,
      total: total,
      discountTotal: discountTotal,
      activeTicketDiscountTotal: activeTicketDiscountTotal,
      redemptionCodeDiscountTotal: redemptionCodeDiscountTotal,
      accumulativeDiscountTotal: accumulativeDiscountTotal,
      accumulativeProgress: accumulativeProgress,
      currency: _serverCurrency,
    );
  }

  void clear() {
    _groupByPurchasableId.clear();
    _unavailableReasons.clear();
    _addingIds.clear();
    _removingIds.clear();
    _cart = CartModel.empty();
    _serverRedeemedItems = const [];
    _serverSubtotal = '0';
    _serverTotal = '0';
    _serverDiscountTotal = '0';
    _serverActiveTicketDiscountTotal = '0';
    _serverRedemptionCodeDiscountTotal = '0';
    _serverAccumulativeDiscountTotal = '0';
    _serverAccumulativeProgress = null;
    _serverCurrency = 'EGP';
    _isLoading = false;
    _hasError = false;
    _loaded = false;
    notifyListeners();
  }
}
