import 'package:dio/dio.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/config/payment_feature_flags.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/data/models/cart/cart_api_model.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';
import 'package:fwz/data/repositories/cart_repository.dart';
import 'package:fwz/data/repositories/checkout_repository.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/features/cart/model/cart_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Cart page state: passthrough to CartProvider plus add/remove, redemption
/// codes and checkout.
class CartViewModel extends ChangeNotifier {
  CartViewModel();

  CartProvider get _cp => CartProvider.instance;

  // Passthrough getters
  CartModel get cart => _cp.cart;
  bool get isLoading => _cp.isLoading;
  bool get hasError => _cp.hasError;
  bool get isEmpty => _cp.isEmpty;
  int get cartCount => _cp.cartCount;
  String get currency => _cp.cart.currency;

  /// Subtotal from GET /cart (the summary's "Subtotal" line).
  String get subtotal => _cp.cart.displaySubtotal;

  String get total => _cp.cart.total;

  /// Raw discountTotal; use the per-source totals for the breakdown lines.
  String get discountTotal => _cp.cart.discountTotal;

  /// Savings from each ticket's own promotional `activeDiscount`, summed
  /// across the cart — the "Ticket Discount" line.
  String get ticketDiscountTotal => _cp.cart.displayTicketDiscount;

  /// True when at least one item has an active per-ticket discount, so the
  /// "Ticket Discount" line should render.
  bool get hasTicketDiscount => _cp.cart.hasTicketDiscount;

  /// The cart-wide accumulative discount amount — the "Accumulative
  /// Discount" line.
  String get cartWideDiscountTotal => _cp.cart.displayCartWideDiscount;

  /// The cart-wide tiered discount is active (separate from per-ticket ones).
  bool get hasCartDiscount => _cp.cart.hasDiscount;

  /// Tiered-discount progress (null with no eligible items).
  CartAccumulativeDiscountInfo? get accumulativeProgress =>
      _cp.cart.accumulativeProgress;

  /// True when any cart item was flagged unavailable by a checkout failure —
  /// dims "Proceed to Checkout" until the user removes/reduces that item.
  bool get hasUnavailableItems => _cp.hasUnavailableItems;

  // Per-item busy state
  final Set<String> _removingPurchasableIds = {};
  final Set<String> _addingPurchasableIds = {};

  bool isRemoving(String purchasableId) =>
      _removingPurchasableIds.contains(purchasableId);

  bool isAdding(String purchasableId) =>
      _addingPurchasableIds.contains(purchasableId);

  // Add error banner: _addError is its message; _limitedIds are the items
  // whose "+" is dimmed (cleared on dismiss or any removal).
  String? _addError;
  String? get addError => _addError;

  final Set<String> _limitedIds = {};

  /// True only for items whose purchasableId is in _limitedIds.
  bool isPlusLimited(String purchasableId) =>
      _addError != null && _limitedIds.contains(purchasableId);

  void clearAddError() {
    if (_addError == null) return;
    _addError = null;
    _limitedIds.clear();
    notifyListeners();
  }

  // Analytics: page open
  void logCartViewed() {
    AnalyticsService.logCartViewed(
      itemCount: _cp.cartCount,
      subtotal: _cp.cart.subtotalValue,
      currency: _cp.cart.currency.isNotEmpty ? _cp.cart.currency : 'EGP',
    );
  }

  // Analytics: checkout
  void logCheckoutStarted() {
    final currency = _cp.cart.currency.isNotEmpty ? _cp.cart.currency : 'EGP';
    AnalyticsService.logCartCheckoutStarted(
      itemCount: _cp.cartCount,
      subtotal: _cp.cart.subtotalValue,
      currency: currency,
    );
    // Meta standard fb_mobile_initiated_checkout.
    MetaEventsService.logInitiatedCheckout(
      totalPrice: _cp.cart.subtotalValue,
      currency: currency,
      numItems: _cp.cartCount,
    );
  }

  // Remove one unit
  Future<void> removeItem(CartItemModel item) async {
    _removingPurchasableIds.add(item.purchasableId);
    // Removing a ticket clears the limit banner — user is making space
    _addError = null;
    _limitedIds.clear();
    notifyListeners();

    final success = await _cp.removeItem(item.purchasableId);

    if (success) {
      final quantityAfter = _cp.quantityInCart(item.purchasableId);
      AnalyticsService.logCartItemRemoved(
        ticketId: item.purchasableId,
        ticketName: item.title,
        tierName: item.tierName,
        unitPrice: item.unitPriceValue,
        currency: _cp.cart.currency.isNotEmpty ? _cp.cart.currency : 'EGP',
        quantityAfter: quantityAfter,
      );
    }

    _removingPurchasableIds.remove(item.purchasableId);
    notifyListeners();
  }

  // Add one unit
  Future<void> addItem(CartItemModel item, BuildContext context) async {
    _addingPurchasableIds.add(item.purchasableId);

    // If the banner is already showing, mark this item limited immediately
    // (the server will reject it anyway — no need to wait for the round-trip).
    if (_addError != null) {
      _limitedIds.add(item.purchasableId);
    }

    notifyListeners();

    final result = await _cp.addItem(
      purchasableType: CartPurchasableType.fromString(item.purchasableType),
      purchasableId: item.purchasableId,
    );

    if (result.success) {
      _limitedIds.remove(item.purchasableId);
      if (_limitedIds.isEmpty) _addError = null;

      final quantityAfter = _cp.quantityInCart(item.purchasableId);
      AnalyticsService.logCartItemAdded(
        ticketId: item.purchasableId,
        ticketName: item.title,
        tierName: item.tierName,
        unitPrice: item.unitPriceValue,
        currency: _cp.cart.currency.isNotEmpty ? _cp.cart.currency : 'EGP',
        quantityAfter: quantityAfter,
      );
    } else if (result.error != null && context.mounted) {
      _limitedIds.add(item.purchasableId);
      // Banner for limit errors, and for other errors when none is shown.
      if (result.error!.code == AppErrorCode.unprocessableContent ||
          _addError == null) {
        _addError = AppErrorMapper.map(result.error!, context);
      }
    }

    _addingPurchasableIds.remove(item.purchasableId);
    notifyListeners();
  }

  // Redemption code
  String _redemptionCode = '';
  String get redemptionCode => _redemptionCode;

  bool _isRedeemLoading = false;
  bool get isRedeemLoading => _isRedeemLoading;

  bool _isRemoveCodeLoading = false;
  bool get isRemoveCodeLoading => _isRemoveCodeLoading;

  String? _redeemError;
  String? get redeemError => _redeemError;

  /// The CONFIRM_* response awaiting the user (drives the confirm sheet).
  ApplyRedemptionCodeResponse? _pendingConfirm;
  ApplyRedemptionCodeResponse? get pendingConfirm => _pendingConfirm;

  void clearPendingConfirm() {
    _pendingConfirm = null;
    notifyListeners();
  }

  /// Set by the "cannot replace an owned ticket" 422; the section shows its
  /// own sheet.
  CartCannotReplaceInfo? _cannotReplaceInfo;
  CartCannotReplaceInfo? get cannotReplaceInfo => _cannotReplaceInfo;

  void clearCannotReplaceInfo() {
    if (_cannotReplaceInfo == null) return;
    _cannotReplaceInfo = null;
    // Also clear the fallback error text shown under the input.
    _redeemError = null;
    notifyListeners();
  }

  // Getters that surface CartProvider / CartModel state to the view
  String? get appliedCode => _cp.cart.appliedCode;
  bool get hasAppliedCode => appliedCode != null;
  bool get hasRedemptionDiscount => _cp.cart.hasRedemptionDiscount;
  String get redemptionCodeDiscountTotal =>
      _cp.cart.displayRedemptionCodeDiscount;
  List<CartRedeemedItemModel> get redeemedItems => _cp.cart.redeemedItems;

  void onRedemptionCodeChanged(String value) {
    _redemptionCode = value;
    _redeemError = null;
    notifyListeners();
  }

  Future<void> applyRedemptionCode(BuildContext context) async {
    final code = _redemptionCode.trim();
    if (code.isEmpty) return;
    _isRedeemLoading = true;
    _redeemError = null;
    _pendingConfirm = null;
    _cannotReplaceInfo = null;
    notifyListeners();
    try {
      final result = await CartRepository.instance.applyRedemptionCode(code);
      if (result.requiresConfirmation) {
        // CONFIRM_*: validated, not applied; leave the cart untouched (the
        // owned-ticket reply's cart is a stub) and keep the code for confirm
        _pendingConfirm = result;
      } else if (result.isApplied || result.isAlreadyApplied) {
        // Applied (now or before): sync the real cart
        _cp.applyServerCart(result.cart);
        _redemptionCode = '';
      }
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        _redeemError = _mapRedemptionError(inner, context);
      } else {
        _redeemError = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
    } catch (_) {
      _redeemError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    }
    _isRedeemLoading = false;
    notifyListeners();
  }

  /// POST /cart/codes/confirm: performs the action and applies the code;
  /// returns the updated cart directly.
  Future<void> confirmRedemptionCode(BuildContext context) async {
    final code = _redemptionCode.trim();
    if (code.isEmpty) return;
    _isRedeemLoading = true;
    _redeemError = null;
    _cannotReplaceInfo = null;
    notifyListeners();
    try {
      final updatedCart = await CartRepository.instance.confirmRedemptionCode(
        code,
      );
      _cp.applyServerCart(updatedCart);
      _redemptionCode = '';
      _pendingConfirm = null;
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        _redeemError = _mapRedemptionError(inner, context);
      } else {
        _redeemError = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
    } catch (_) {
      _redeemError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    }
    _isRedeemLoading = false;
    notifyListeners();
  }

  Future<void> removeRedemptionCode(String code) async {
    _isRemoveCodeLoading = true;
    notifyListeners();
    try {
      final updatedCart = await CartRepository.instance.removeRedemptionCode(
        code,
      );
      _cp.applyServerCart(updatedCart);
    } catch (_) {}
    _isRemoveCodeLoading = false;
    notifyListeners();
  }

  String _mapRedemptionError(AppError error, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (error.code == AppErrorCode.validationFailed) {
      return l.cartRedemptionValidationError;
    }
    if (error.code == AppErrorCode.unprocessableContent) {
      // "Cannot replace" (has ownedTicketId): check before "already own it".
      final ownedTicketId = error.details?['ownedTicketId'] as String?;
      final ownedUserTicketId = error.details?['ownedUserTicketId'] as String?;
      if (ownedTicketId != null && ownedUserTicketId != null) {
        _cannotReplaceInfo = CartCannotReplaceInfo(
          ownedUserTicketId: ownedUserTicketId,
          ownedTicketId: ownedTicketId,
          targetTicketId: error.details?['targetTicketId'] as String? ?? '',
        );
        return l.cartRedemptionCannotReplace;
      }
      // "Already own this ticket" (ownedUserTicketId, no status key)
      if (error.details?['ownedUserTicketId'] != null) {
        return l.cartRedemptionAlreadyOwned;
      }
      final status = error.details?['status'] as String?;
      // Event day already passed (a ticket object, no status key)
      if (status == null && error.details?['ticket'] != null) {
        return l.cartRedemptionEventDayPassed;
      }
      switch (status) {
        case 'INACTIVE':
          return l.cartRedemptionInactive;
        case 'EXPIRED':
          return l.cartRedemptionExpired;
        case 'ALREADY_USED':
          return l.cartRedemptionAlreadyUsed;
        case 'NOT_STARTED':
          return l.cartRedemptionNotStarted;
        case 'USER_ALREADY_USED':
          return l.cartRedemptionUserAlreadyUsed;
        case 'USAGE_LIMIT_REACHED':
          return l.cartRedemptionUserUsage;
        case 'ALREADY_APPLIED':
          return l.cartRedemptionAlreadyApplied;
        default:
          return l.cartRedemptionInvalidCode;
      }
    }
    return AppErrorMapper.map(error, context);
  }

  // Checkout loading state
  bool _isCheckoutLoading = false;

  /// Profile check or POST /checkout in flight (one continuous spinner).
  bool get isCheckoutLoading => _isCheckoutLoading || _isProfileCheckLoading;

  // Profile gate (always re-fetches GET /me; the cache can be stale)
  bool _isProfileCheckLoading = false;

  /// True when GET /me has both first and last name. Fails open: checkout
  /// enforces the same rule server-side.
  Future<bool> ensureProfileComplete() async {
    _isProfileCheckLoading = true;
    notifyListeners();
    try {
      final user = await ProfileRepository.instance.getProfile();
      final hasFirstName = user.firstName?.trim().isNotEmpty ?? false;
      final hasLastName = user.lastName?.trim().isNotEmpty ?? false;
      return hasFirstName && hasLastName;
    } catch (_) {
      return true;
    } finally {
      _isProfileCheckLoading = false;
      notifyListeners();
    }
  }

  /// POST /checkout; null on error. [payWithValu] sends CARD_ONLY. An
  /// unavailable-ticket error flags that item in the cart.
  Future<CheckoutResponse?> initiateCheckout({bool payWithValu = false}) async {
    if (_isCheckoutLoading) return null;
    _isCheckoutLoading = true;
    notifyListeners();

    try {
      return await CheckoutRepository.instance.initiateCheckout(
        paymentMode: (payWithValu && PaymentFeatureFlags.valuEnabled)
            ? 'CARD_ONLY'
            : 'STANDARD',
      );
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        final ticketId = _unavailableTicketId(inner);
        if (ticketId != null) {
          _cp.markItemUnavailable(ticketId, inner.code);
        }
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      _isCheckoutLoading = false;
      notifyListeners();
    }
  }

  /// The ticket id from an "unavailable ticket" checkout error, else null.
  String? _unavailableTicketId(AppError error) {
    const unavailableCodes = {
      AppErrorCode.ticketQuantityUnavailable,
      AppErrorCode.unprocessableContent,
    };
    if (!unavailableCodes.contains(error.code)) return null;

    final ticket = error.details?['ticket'];
    if (ticket is Map<String, dynamic>) {
      return ticket['id'] as String?;
    }
    return null;
  }

  String formatPrice(String amount, String curr, {String? freeLabel}) {
    final d = double.tryParse(amount);
    if (d == null) return '$curr $amount';
    if (freeLabel != null && d == 0) return freeLabel;
    final formatted = formatAmount(d);
    return '$curr $formatted';
  }
}
