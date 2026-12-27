import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/config/payment_feature_flags.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/services/paymob/paymob_sdk_service.dart';
import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/models/ticket/ticket_switch_model.dart';
import 'package:fwz/data/repositories/checkout_repository.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:fwz/features/my_tickets/model/switch_candidate_model.dart';
import 'package:material_ui/material_ui.dart';

enum SwitchStep { chooseTarget, confirm, verifying, success, fail }

const int _kMaxVerifyRetries = 5;
const Duration _kVerifyRetryDelay = Duration(seconds: 2);

/// Switch/upgrade sheet flow: choose a target (GET .../switch/options), quote
/// on Continue, confirm, then pay and verify like checkout when required.
class SwitchTicketViewModel extends ChangeNotifier {
  SwitchTicketViewModel({
    required this.sourceUserTicketId,
    required this.sourceTicketId,
    required this.eventId,
    required this.eventDayId,
    required String sourceTitle,
    required String sourceTierName,
    required String sourceTierColorHex,
    required String sourceDateLabel,
    required double sourcePrice,
    required this.currency,
    TicketSwitchQuoteResponse? initialQuote,
    SwitchCandidateModel? initialTargetCandidate,
  }) : _sourceTitle = sourceTitle,
       _sourceTierName = sourceTierName,
       _sourceTierColorHex = sourceTierColorHex,
       _sourceDateLabel = sourceDateLabel,
       _sourcePrice = sourcePrice {
    // Pre-quoted launch (browse Upgrade button): start on confirm with the
    // single injected candidate; no list request.
    if (initialQuote != null && initialTargetCandidate != null) {
      _quote = initialQuote;
      _candidates = [initialTargetCandidate];
      _selectedTicketId = initialTargetCandidate.ticketId;
      _isLoadingCandidates = false;
      _step = SwitchStep.confirm;
      _skippedChooseTarget = true;
    }
  }

  /// True when this instance started directly on confirm (pre-quoted
  /// browse launch) — the confirm step hides its back arrow.
  bool _skippedChooseTarget = false;
  bool get skippedChooseTarget => _skippedChooseTarget;

  // Step
  SwitchStep _step = SwitchStep.chooseTarget;
  SwitchStep get step => _step;

  // Source ticket: ids are fixed; display fields are replaced by the
  // options response.
  final String sourceUserTicketId;
  final String sourceTicketId;
  final String eventId;
  final String eventDayId;

  String _sourceTitle;
  String get sourceTitle => _sourceTitle;

  String _sourceTierName;
  String get sourceTierName => _sourceTierName;

  String _sourceTierColorHex;
  String get sourceTierColorHex => _sourceTierColorHex;

  String _sourceDateLabel;
  String get sourceDateLabel => _sourceDateLabel;

  double _sourcePrice;
  double get sourcePrice => _sourcePrice;

  final String currency;

  /// Replaces the display fields with the options response's sourceTicket;
  /// the caller notifies.
  void _applySourceTicket(BrowseTicketModel t) {
    _sourceTitle = t.title;
    _sourceTierName = t.ticketType?.title ?? _sourceTierName;
    _sourceTierColorHex = t.ticketType?.iconColor ?? _sourceTierColorHex;
    _sourceDateLabel = t.eventDay?.date ?? _sourceDateLabel;
    _sourcePrice = t.effectivePriceValue;
  }

  String get sourcePriceDisplay => formatAmount(sourcePrice);

  Color get sourceTierColor =>
      parseHexColor(sourceTierColorHex) ?? kTierFallbackColor;

  String get sourceTierAndDate {
    final date = formatEventDateShort(sourceDateLabel);
    if (sourceTierName.isEmpty) return date;
    if (date.isEmpty) return sourceTierName;
    return '$sourceTierName - $date';
  }

  // Candidate list (chooseTarget step)
  bool _isLoadingCandidates = true;
  bool get isLoadingCandidates => _isLoadingCandidates;

  String? _candidatesError;
  String? get candidatesError => _candidatesError;

  List<SwitchCandidateModel> _candidates = [];
  List<SwitchCandidateModel> get candidates => _candidates;

  String? _selectedTicketId;
  String? get selectedTicketId => _selectedTicketId;

  bool get canContinue => _selectedTicketId != null;

  /// Local selection only (no request); clears any stale quote.
  void selectCandidate(String ticketId) {
    final match = _candidates.where((c) => c.ticketId == ticketId);
    if (match.isEmpty || !match.first.isSelectable) return;
    if (_selectedTicketId == ticketId) return;
    _selectedTicketId = ticketId;
    _quote = null;
    _quoteError = null;
    notifyListeners();
  }

  /// Selected candidate; supplies the TO card's tier color and date, which the
  /// quote lacks.
  SwitchCandidateModel? get selectedCandidate {
    final id = _selectedTicketId;
    if (id == null) return null;
    for (final c in _candidates) {
      if (c.ticketId == id) return c;
    }
    return null;
  }

  Color get targetTierColor =>
      parseHexColor(selectedCandidate?.tierIconColorHex) ?? kTierFallbackColor;

  String get targetTierAndDate {
    final candidate = selectedCandidate;
    final tierName = candidate?.tierName ?? _quote?.targetTicket.type ?? '';
    final date = formatEventDateShort(candidate?.dateLabel ?? '');
    if (tierName.isEmpty) return date;
    if (date.isEmpty) return tierName;
    return '$tierName - $date';
  }

  /// Loads candidates and refreshes the source fields from one GET
  /// .../switch/options call (keyed by the owned ticket id).
  Future<void> loadCandidates(BuildContext context) async {
    _isLoadingCandidates = true;
    _candidatesError = null;
    notifyListeners();

    try {
      final res = await UserTicketRepository.instance.getSwitchOptions(
        sourceUserTicketId,
      );
      _applySourceTicket(res.sourceTicket);
      _candidates = _buildCandidates(res.options);
    } on DioException catch (e) {
      final inner = e.error;
      _candidatesError = AppErrorMapper.map(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
    } catch (_) {
      _candidatesError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      _isLoadingCandidates = false;
      notifyListeners();
    }
  }

  /// Candidate rows with badges against the real source price; the id and
  /// sold-out checks are a defensive filter (the server already scopes).
  List<SwitchCandidateModel> _buildCandidates(List<BrowseTicketModel> options) {
    final eligible = options.where((t) {
      if (t.id == sourceTicketId) return false;
      if (t.isSoldOut || !t.isPurchasable) return false;
      return true;
    }).toList();

    const epsilon = 0.001;

    final built = eligible.map((t) {
      final price = t.effectivePriceValue;
      final SwitchCandidateBadge badge;
      if (price < sourcePrice - epsilon) {
        badge = SwitchCandidateBadge.ineligible;
      } else if ((price - sourcePrice).abs() <= epsilon) {
        badge = SwitchCandidateBadge.samePrice;
      } else {
        badge = SwitchCandidateBadge.upgrade;
      }

      return SwitchCandidateModel(
        ticketId: t.id,
        title: t.title,
        tierName: t.ticketType?.title ?? '',
        tierIconColorHex: t.ticketType?.iconColor ?? kTierFallbackHex,
        dateLabel: t.eventDay?.date ?? '',
        price: price,
        currency: 'EGP',
        badge: badge,
        diffFromSource: price - sourcePrice,
      );
    }).toList();

    // Eligible first by price, then the ineligible (lower price) ones.
    built.sort((a, b) {
      final aIneligible = a.badge == SwitchCandidateBadge.ineligible;
      final bIneligible = b.badge == SwitchCandidateBadge.ineligible;
      if (aIneligible != bIneligible) return aIneligible ? 1 : -1;
      return a.price.compareTo(b.price);
    });

    return built;
  }

  // Quote
  bool _isQuoting = false;
  bool get isQuoting => _isQuoting;

  String? _quoteError;
  String? get quoteError => _quoteError;

  TicketSwitchQuoteResponse? _quote;
  TicketSwitchQuoteResponse? get quote => _quote;

  Future<void> _fetchQuote(BuildContext context) async {
    final targetId = _selectedTicketId;
    if (targetId == null) return;

    _isQuoting = true;
    _quoteError = null;
    notifyListeners();

    try {
      final res = await UserTicketRepository.instance.quoteSwitch(
        userTicketId: sourceUserTicketId,
        targetTicketId: targetId,
      );
      _quote = res;
    } on DioException catch (e) {
      final inner = e.error;
      _quoteError = AppErrorMapper.mapTicketSwitch(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
    } catch (_) {
      _quoteError = AppErrorMapper.mapTicketSwitch(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    } finally {
      _isQuoting = false;
      notifyListeners();
    }
  }

  /// Continue: the only point the quote is fetched; advances on success.
  Future<void> goToConfirm(BuildContext context) async {
    if (_selectedTicketId == null || _isQuoting) return;
    await _fetchQuote(context);
    if (_quote != null) {
      _step = SwitchStep.confirm;
      notifyListeners();
    }
  }

  void backToChooseTarget() {
    _step = SwitchStep.chooseTarget;
    _quoteError = null;
    notifyListeners();
  }

  // Submit (confirm step)
  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting || _isProfileCheckLoading;

  // Which confirm button is in flight, so only that one spins.
  bool _isValuSubmitting = false;
  bool get isValuSubmitting => _isValuSubmitting;

  // GET /me name check before a paid switch; folded into [isSubmitting].
  bool _isProfileCheckLoading = false;

  /// True when GET /me has first and last names (a paid switch creates an
  /// order, like checkout). Fail-open: the server enforces it anyway.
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

  String? _submitError;
  String? get submitError => _submitError;

  String _orderMerchantRef = '';
  String get orderMerchantRef => _orderMerchantRef;
  String _orderId = '';
  bool _deepLinkIsSuccess = true;

  // Display fallback for the no-payment (instant) success case.
  String? _newTicketTitle;
  String? get newTicketTitle => _newTicketTitle;

  String? _newTierName;
  String? get newTierName => _newTierName;

  /// Confirms the switch; [payWithValu] sends the card-only payment mode.
  Future<void> submit(BuildContext context, {bool payWithValu = false}) async {
    final targetId = _selectedTicketId;
    final q = _quote;
    if (targetId == null || q == null || _isSubmitting) return;

    _isSubmitting = true;
    if (payWithValu) _isValuSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      final res = await UserTicketRepository.instance.confirmSwitch(
        userTicketId: sourceUserTicketId,
        targetTicketId: targetId,
        paymentMode: (payWithValu && PaymentFeatureFlags.valuEnabled)
            ? 'CARD_ONLY'
            : 'STANDARD',
      );
      // The source ticket changes (now, or once paid): drop the saved list.
      unawaited(ApiCache.instance.invalidatePath(ApiEndpoints.userTicketsMe));

      if (!res.requiresPayment) {
        // Already complete — no SDK, no verify.
        final newTicket = res.newUserTicket;
        _newTicketTitle = newTicket?.ticket.title ?? q.targetTicket.name;
        _newTierName =
            newTicket?.ticket.ticketType.title ?? q.targetTicket.type;
        _step = SwitchStep.success;
        _isSubmitting = false;
        _isValuSubmitting = false;
        notifyListeners();
        return;
      }

      final payment = res.payment;
      final pk = payment?.paymentPublicKey;
      final csk = payment?.paymentClientSecret;

      if (payment == null ||
          pk == null ||
          pk.isEmpty ||
          csk == null ||
          csk.isEmpty) {
        _submitError = AppErrorMapper.mapTicketSwitch(
          AppError(code: AppErrorCode.unknown),
          context,
        );
        _isSubmitting = false;
        _isValuSubmitting = false;
        notifyListeners();
        return;
      }

      _orderMerchantRef = payment.orderMerchantRef;
      _orderId = res.orderId;

      final PaymobTransactionResult sdkResult;
      try {
        sdkResult = await PaymobSdkService.pay(
          publicKey: pk,
          clientSecret: csk,
          appName: 'FWZ',
          showSaveCard: false,
          saveCardDefault: false,
        );
      } on PaymobSdkException catch (e) {
        _submitError = e.message;
        _isSubmitting = false;
        _isValuSubmitting = false;
        notifyListeners();
        return;
      }

      _isSubmitting = false;
      _isValuSubmitting = false;

      switch (sdkResult) {
        case PaymobTransactionResult.success:
        case PaymobTransactionResult.pending:
          _deepLinkIsSuccess = true;
          _step = SwitchStep.verifying;
          notifyListeners();
          await _verify(bestEffortOnly: false);
          break;
        case PaymobTransactionResult.failure:
          _deepLinkIsSuccess = false;
          _step = SwitchStep.verifying;
          notifyListeners();
          await _verify(bestEffortOnly: true);
          break;
        case PaymobTransactionResult.unknown:
          _step = SwitchStep.fail;
          notifyListeners();
          break;
      }
    } on DioException catch (e) {
      final inner = e.error;
      _submitError = AppErrorMapper.mapTicketSwitch(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
      _isSubmitting = false;
      _isValuSubmitting = false;
      notifyListeners();
    } catch (_) {
      _submitError = AppErrorMapper.mapTicketSwitch(
        AppError(code: AppErrorCode.unknown),
        context,
      );
      _isSubmitting = false;
      _isValuSubmitting = false;
      notifyListeners();
    }
  }

  /// Fail-screen "Try Again" after a submit error: back to confirm.
  void retryFromConfirm() {
    _step = SwitchStep.confirm;
    _submitError = null;
    notifyListeners();
  }

  // Verify payment (verifying step)
  bool _isVerifying = false;
  bool get isVerifying => _isVerifying;

  String? _verifyError;
  String? get verifyError => _verifyError;

  VerifyPaymentResponse? _verified;
  VerifyPaymentResponse? get verified => _verified;

  /// Last fail was an inconclusive verify, so "Try Again" re-verifies.
  bool _lastFailWasVerifyTimeout = false;
  bool get canRetryVerifyOnly => _lastFailWasVerifyTimeout;

  Future<void> _verify({required bool bestEffortOnly}) async {
    _isVerifying = true;
    _verifyError = null;
    notifyListeners();

    // Rejected path — single best-effort verify, always resolves to fail.
    if (bestEffortOnly) {
      try {
        _verified = await CheckoutRepository.instance.verifyPayment(
          _orderMerchantRef,
        );
      } catch (_) {
        // Best-effort — ignore network errors here, still resolves to fail.
      }
      _lastFailWasVerifyTimeout = false;
      _step = SwitchStep.fail;
      _isVerifying = false;
      notifyListeners();
      return;
    }

    // Success path — poll up to _kMaxVerifyRetries.
    try {
      VerifyPaymentResponse? lastRes;

      for (int attempt = 1; attempt <= _kMaxVerifyRetries; attempt++) {
        if (attempt > 1) await Future.delayed(_kVerifyRetryDelay);

        final res = await CheckoutRepository.instance.verifyPayment(
          _orderMerchantRef,
        );
        lastRes = res;

        if (res.isSuccess) break;
        if (res.status != 'AWAITING_PAYMENT') break;
      }

      final res = lastRes!;
      _verified = res;

      if (res.isSuccess) {
        _step = SwitchStep.success;
      } else if (res.status == 'AWAITING_PAYMENT') {
        _lastFailWasVerifyTimeout = true;
        _step = SwitchStep.fail;
      } else {
        _lastFailWasVerifyTimeout = false;
        _step = SwitchStep.fail;
      }
    } catch (_) {
      _lastFailWasVerifyTimeout = true;
      _step = SwitchStep.fail;
    }

    _isVerifying = false;
    notifyListeners();
  }

  Future<void> retryVerify() => _verify(bestEffortOnly: !_deepLinkIsSuccess);

  // Success screen display
  VerifyPaymentItem? get _lastVerifiedItem {
    final items = _verified?.items;
    if (items == null || items.isEmpty) return null;
    return items.last;
  }

  String get displayTicketTitle =>
      _lastVerifiedItem?.ticketTitle ?? _newTicketTitle ?? '';
  String get displayTierName =>
      _lastVerifiedItem?.ticketTypeTitle ?? _newTierName ?? '';

  String get orderId => _orderId;
}
