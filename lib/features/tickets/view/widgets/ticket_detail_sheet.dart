import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/models/ticket/ticket_feature_model.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:fwz/features/my_tickets/view/widgets/ticket_code_reveal_sheet.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/model/tickets_feature_flags.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_feature_row.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_sheet_parts.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_sponsors_widget.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_upgrade_launcher.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:shimmer/shimmer.dart';

/// Ticket detail sheet: fixed hero image, scrollable details (re-fetched on
/// open) and a pinned button with the same states as the card.
class TicketDetailSheet extends StatelessWidget {
  final TicketCard card;
  final TicketsViewModel vm;
  final bool isDark;
  final String tierName;

  const TicketDetailSheet._({
    required this.card,
    required this.vm,
    required this.isDark,
    required this.tierName,
  });

  static Future<void> show(
    BuildContext context, {
    required TicketCard card,
    required TicketsViewModel vm,
    required bool isDark,
    required String tierName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.none,
      useSafeArea: false,
      builder: (_) => TicketDetailSheet._(
        card: card,
        vm: vm,
        isDark: isDark,
        tierName: tierName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // 80% of the screen, but never under the top safe area
    final maxHeight = math.min(
      media.size.height * 0.80,
      media.size.height - media.padding.top - 16.h,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: _SheetBody(card: card, vm: vm, isDark: isDark, tierName: tierName),
    );
  }
}

class _SheetBody extends StatefulWidget {
  final TicketCard card;
  final TicketsViewModel vm;
  final bool isDark;
  final String tierName;

  const _SheetBody({
    required this.card,
    required this.vm,
    required this.isDark,
    required this.tierName,
  });

  @override
  State<_SheetBody> createState() => _SheetBodyState();
}

class _SheetBodyState extends State<_SheetBody> {
  // Fresh GET /tickets/:id on every open; widget.card only seeds the id
  BrowseTicketModel? _ticket;
  bool _isLoading = true;
  String? _error;

  // Owned ticket: real feature status from GET /user-tickets/me/:id
  // (fail-open), shown with the shared OwnedTicketFeatureList
  String? _ownedUserTicketId;
  List<UserTicketFeatureModel> _ownedFeatures = const [];

  /// True until _fetchOwnedFeatures resolves; the shimmer shows only while
  /// there is no plain feature list either.
  bool _isLoadingOwnedFeatures = true;
  String? _revealingFeatureId;
  final Map<String, String> _revealedCodes = {};

  void _refresh() => setState(() {});

  String get _currency {
    final c = CartProvider.instance.cart.currency;
    return c.isNotEmpty ? c : 'EGP';
  }

  Future<void> _fetchOwnedFeatures() async {
    // Yield first: called from initState, so the not-owned setState must not
    // run synchronously during build
    await Future<void>.value();
    final userTicketId = widget.vm.ownedUserTicketIdForTicketId(widget.card.id);
    if (userTicketId == null) {
      if (mounted) setState(() => _isLoadingOwnedFeatures = false);
      return;
    }
    try {
      final detail = await UserTicketRepository.instance.getUserTicketDetail(
        userTicketId,
      );
      if (!mounted) return;
      setState(() {
        _ownedUserTicketId = userTicketId;
        _ownedFeatures = detail.features;
        _isLoadingOwnedFeatures = false;
        // Seed the reveal cache with codes the API already sent (REVEALED)
        for (final f in detail.features) {
          if (f.type == TicketFeatureType.code &&
              (f.code?.isNotEmpty ?? false)) {
            _revealedCodes[f.featureId] = f.code!;
          }
        }
      });
    } catch (e, st) {
      // Fail-open: the plain feature list stays
      log.error(
        '[TicketDetailSheet] load owned features failed',
        e,
        st,
      );
      if (mounted) setState(() => _isLoadingOwnedFeatures = false);
    }
  }

  /// Owned CODE feature tap (as in MyTicketDetailSheet): re-open a cached
  /// code, else reveal it, cache it and open TicketCodeRevealSheet.
  Future<void> _onFeatureTap(
    BuildContext context,
    UserTicketFeatureModel feature,
  ) async {
    final id = feature.featureId;

    final cached = _revealedCodes[id];
    if (cached != null) {
      await TicketCodeRevealSheet.show(
        context,
        featureName: feature.name,
        code: cached,
      );
      return;
    }
    if (_revealingFeatureId != null || _ownedUserTicketId == null) return;

    setState(() => _revealingFeatureId = id);
    try {
      final code = await UserTicketRepository.instance.revealFeatureCode(
        userTicketId: _ownedUserTicketId!,
        featureId: id,
      );
      if (!mounted) return;
      setState(() => _revealedCodes[id] = code);
      if (context.mounted) {
        await TicketCodeRevealSheet.show(
          context,
          featureName: feature.name,
          code: code,
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      final inner = e.error;
      final msg = AppErrorMapper.map(
        inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
        context,
      );
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e, st) {
      log.error('[TicketDetailSheet] reveal code failed', e, st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.ticketFeatureRevealError),
        ),
      );
    } finally {
      if (mounted) setState(() => _revealingFeatureId = null);
    }
  }

  Future<void> _fetch() async {
    try {
      final ticket = await UserTicketRepository.instance.getTicketById(
        widget.card.id,
      );
      if (!mounted) return;
      setState(() {
        _ticket = ticket;
        _isLoading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final inner = e.error;
      setState(() {
        _error = AppErrorMapper.map(
          inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
          context,
        );
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppErrorMapper.map(
          AppError(code: AppErrorCode.unknown),
          context,
        );
        _isLoading = false;
      });
    }
  }

  /// [TicketCard] from the fetched [t] (as TicketsViewModel._toCard, minus
  /// venue, which isn't in this payload).
  TicketCard _cardFromTicket(BrowseTicketModel t) => TicketCard.fromBrowse(
    t,
    agenda: (t.eventDay?.agenda ?? [])
        .where((a) => a.activity.trim().isNotEmpty)
        .map((a) => TicketAgendaItem(time: a.time, title: a.activity))
        .toList(),
  );

  @override
  void initState() {
    super.initState();
    widget.vm.addListener(_refresh);
    CartProvider.instance.addListener(_refresh);
    _fetch();
    _fetchOwnedFeatures();
  }

  @override
  void dispose() {
    widget.vm.removeListener(_refresh);
    CartProvider.instance.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    if (_isLoading) {
      return _TicketDetailLoading(isDark: isDark);
    }
    if (_error != null || _ticket == null) {
      return _TicketDetailError(isDark: isDark, message: _error);
    }

    final card = _cardFromTicket(_ticket!);
    final vm = widget.vm;
    final quantity = vm.quantityInCart(card.id);
    final isAdding = vm.isTicketAdding(card.id);
    final isRemoving = vm.isTicketRemoving(card.id);
    final isSwapping = vm.isTicketSwapping(card.id);
    final isCartLoading = CartProvider.instance.isLoading;
    final l10n = AppLocalizations.of(context)!;
    final safeBottom = AppSafeArea.pinnedButtonBottomInset(context);
    final bg = context.eventColors.bgCanvas;

    // Same-day lock exactly as TicketCardWidget computes it (ownership wins)
    final ownership = vm.ownershipStateForCard(card);
    final isLockedBySameDay =
        ownership == TicketOwnershipState.none &&
        (vm.isDaySwapInProgress(card.startDate) ||
            (TicketsFeatureFlags.lockOtherTiersOnSameDayEnabled &&
                quantity == 0 &&
                vm.hasOtherTicketAddedForSameDay(card)));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Fixed hero image (only the content below scrolls)
        TicketSheetHero(card: card, bg: bg),
        // Scrollable content between the hero and the pinned button
        Flexible(
          child: Container(
            width: double.infinity,
            color: bg,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 10.h),
              child: _CardContent(
                card: card,
                isDark: isDark,
                l10n: l10n,
                features: _ticket!.ticketType?.features ?? const [],
                ownedFeatures: _ownedFeatures,
                isLoadingOwnedFeatures: _isLoadingOwnedFeatures,
                revealingFeatureId: _revealingFeatureId,
                revealedCodes: _revealedCodes,
                onFeatureTap: (f) => _onFeatureTap(context, f),
              ),
            ),
          ),
        ),
        _PinnedButton(
          quantity: quantity,
          isAdding: isAdding,
          isRemoving: isRemoving,
          isCartLoading: isCartLoading,
          isDark: isDark,
          card: card,
          l10n: l10n,
          safeBottom: safeBottom,
          // Ownership states, as on the card's action row
          ownership: ownership,
          isUpgradeQuoting: vm.isUpgradeQuoting(card.id),
          onUpgrade: () => showTicketUpgradeFlow(
            context,
            card: card,
            vm: vm,
            currency: _currency,
          ),
          isLockedBySameDay: isLockedBySameDay,
          isSwapping: isSwapping,
          // Browsing is public; the cart needs an account.
          onSwap: () => AuthGate.guard(
            context,
            () => vm.swapTicketForSameDay(
              card,
              tierName: widget.tierName,
              currency: _currency,
            ),
          ),
          onAdd: () => AuthGate.guard(
            context,
            () => vm.addTicketUnit(
              card.id,
              card: card,
              tierName: widget.tierName,
              currency: _currency,
            ),
          ),
          onRemove: () => vm.removeTicketUnit(
            card.id,
            card: card,
            tierName: widget.tierName,
            currency: _currency,
          ),
        ),
      ],
    );
  }
}

class _CardContent extends StatelessWidget {
  final TicketCard card;
  final bool isDark;
  final AppLocalizations l10n;
  final List<TicketFeatureModel> features;

  /// Set only for an owned ticket; replaces the plain [features] list.
  final List<UserTicketFeatureModel> ownedFeatures;
  final bool isLoadingOwnedFeatures;
  final String? revealingFeatureId;
  final Map<String, String> revealedCodes;
  final ValueChanged<UserTicketFeatureModel> onFeatureTap;

  const _CardContent({
    required this.card,
    required this.isDark,
    required this.l10n,
    required this.features,
    required this.ownedFeatures,
    required this.isLoadingOwnedFeatures,
    required this.revealingFeatureId,
    required this.revealedCodes,
    required this.onFeatureTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    final subText = t.textSecondary;
    final primary = t.actionPrimaryBg;
    final borderColor = t.borderDefault;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          card.eventName,
          style: context.eventText.style(EventTextKind.titleLg),
        ),
        if (card.description.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Text(
            card.description,
            style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: subText),
          ),
        ],
        if (card.agenda.isNotEmpty) ...[
          SizedBox(height: 18.h),
          Text(
            l10n.ticketsDetailAgenda,
            style: context.eventText.style(EventTextKind.titleLg),
          ),
          SizedBox(height: 10.h),
          TicketAgendaList(agenda: card.agenda, subText: subText),
        ],
        // Features: the plain list shows at once and is replaced by the owned
        // list once loaded; shimmer only while neither is available
        if (ownedFeatures.isNotEmpty ||
            features.isNotEmpty ||
            isLoadingOwnedFeatures) ...[
          SizedBox(height: 18.h),
          Text(
            l10n.ticketsDetailFeatures,
            style: context.eventText.style(EventTextKind.titleLg),
          ),
          SizedBox(height: 10.h),
          // Owned status list, else the plain list, else shimmer
          ownedFeatures.isNotEmpty
              ? OwnedTicketFeatureList(
                  features: ownedFeatures,
                  isDark: isDark,
                  revealingFeatureId: revealingFeatureId,
                  revealedCodes: revealedCodes,
                  onFeatureTap: onFeatureTap,
                )
              : features.isNotEmpty
              ? TicketFeatureList(features: features, isDark: isDark)
              : TicketFeatureListLoading(isDark: isDark),
          SizedBox(height: 4.h),
        ],
        _PriceRow(card: card, isDark: isDark, subText: subText, l10n: l10n),
        if (card.originalPrice != null) ...[
          SizedBox(height: 6.h),
          TicketSavingsText(card: card),
        ],
        SizedBox(height: 12.h),
        _StartDateRow(card: card, subText: subText, primary: primary),
        if (card.sponsors.isNotEmpty) ...[
          SizedBox(height: 10.h),
          _SponsorsBox(
            sponsors: card.sponsors,
            isDark: isDark,
            borderColor: borderColor,
          ),
        ],
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final TicketCard card;
  final bool isDark;
  final Color subText;
  final AppLocalizations l10n;

  const _PriceRow({
    required this.card,
    required this.isDark,
    required this.subText,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          card.isFree ? l10n.priceFree : 'EGP ${card.displayPrice}',
          // Title slot: the theme's heading face at w900.
          style: context.eventText.style(EventTextKind.displayLg).copyWith(color: context.eventColors.textAccent),
        ),
        if (card.originalPrice != null) ...[
          SizedBox(width: 8.w),
          Text(
            card.isOriginalPriceFree
                ? l10n.priceFree
                : 'EGP ${card.displayOriginalPrice}',
            style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: subText, decoration: TextDecoration.lineThrough, decorationColor: subText),
          ),
        ],
      ],
    );
  }
}

class _StartDateRow extends StatelessWidget {
  final TicketCard card;
  final Color subText;
  final Color primary;

  const _StartDateRow({
    required this.card,
    required this.subText,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PhosphorIcon(
          PhosphorIconsBold.calendarCheck,
          size: 18.r,
          color: context.eventColors.actionPrimaryBg,
        ),
        SizedBox(width: 5.w),
        RichText(
          text: TextSpan(
            style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: subText),
            children: [
              TextSpan(
                text: card.date,
                style: const TextStyle(fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SponsorsBox extends StatelessWidget {
  final List<TicketSponsor> sponsors;
  final bool isDark;
  final Color borderColor;

  const _SponsorsBox({
    required this.sponsors,
    required this.isDark,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: TicketSponsorsGrid(
        sponsors: sponsors,
        isDark: isDark,
        logoHeight: 36,
        maxPerRow: 5,
      ),
    );
  }
}

class _PinnedButton extends StatelessWidget {
  final int quantity;
  final bool isAdding;
  final bool isRemoving;
  final bool isCartLoading;
  final bool isDark;
  final TicketCard card;
  final AppLocalizations l10n;
  final double safeBottom;
  final TicketOwnershipState ownership;
  final bool isUpgradeQuoting;
  final bool isLockedBySameDay;
  final bool isSwapping;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onUpgrade;
  final VoidCallback onSwap;

  const _PinnedButton({
    required this.quantity,
    required this.isAdding,
    required this.isRemoving,
    required this.isCartLoading,
    required this.isDark,
    required this.card,
    required this.l10n,
    required this.safeBottom,
    this.ownership = TicketOwnershipState.none,
    this.isUpgradeQuoting = false,
    this.isLockedBySameDay = false,
    this.isSwapping = false,
    required this.onAdd,
    required this.onRemove,
    required this.onUpgrade,
    required this.onSwap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = context.eventColors.bgCanvas;
    final isBusy = isAdding || isRemoving;
    final isDelete = quantity == 1;

    return Container(
      color: bg,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, safeBottom + 8.h),
      // Ownership first, as on the card's action row
      child: ownership == TicketOwnershipState.owned
          ? CustomButton(
              text: l10n.ticketsOwned,
              icon: PhosphorIconsBold.checkCircle,
              iconLeading: true,
              isEnabled: false,
              onPressed: null,
            )
          : ownership == TicketOwnershipState.included
          // Included: the Add label, disabled (the day is already covered)
          ? CustomButton(
              text: l10n.ticketsAddToCart,
              isEnabled: false,
              onPressed: null,
            )
          : ownership == TicketOwnershipState.upgrade
          ? CustomButton(
              text: l10n.ticketsUpgrade,
              icon: PhosphorIconsBold.arrowUp,
              iconLeading: true,
              // The quote runs on this button (see the launcher)
              isLoading: isUpgradeQuoting,
              onPressed: onUpgrade,
            )
          : isCartLoading
          ? _ButtonShimmer(isDark: isDark)
          // In-flight states first so the tapped button keeps its spinner (the
          // cart's optimistic quantity flips first); Swap outranks both
          : isSwapping
          ? CustomButton(
              text: l10n.ticketsSwap,
              icon: PhosphorIconsBold.arrowsLeftRight,
              iconLeading: true,
              isLoading: true,
              onPressed: onSwap,
            )
          : isAdding
          ? CustomButton(
              text: l10n.ticketsAddToCart,
              isLoading: true,
              onPressed: onAdd,
            )
          : isRemoving && TicketsFeatureFlags.oneTicketPerDayEnabled
          ? _RemoveButton(
              l10n: l10n,
              isDark: isDark,
              isLoading: true,
              onPressed: onRemove,
            )
          // Not in cart: Swap if another in-cart ticket holds the day, else Add
          : quantity == 0
          ? (isLockedBySameDay
                ? CustomButton(
                    text: l10n.ticketsSwap,
                    icon: PhosphorIconsBold.arrowsLeftRight,
                    iconLeading: true,
                    onPressed: onSwap,
                  )
                : CustomButton(text: l10n.ticketsAddToCart, onPressed: onAdd))
          // In cart, one per day: a pink Remove button, as on the card
          : TicketsFeatureFlags.oneTicketPerDayEnabled
          ? _RemoveButton(l10n: l10n, isDark: isDark, onPressed: onRemove)
          // Flag off: quantity stepper
          : Container(
              height: 50.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: context.eventRadii.md,
                border: Border.all(
                  color: context.eventColors.borderDefault,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  // Minus / trash
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: isBusy ? null : onRemove,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        margin: EdgeInsets.all(5.r),
                        decoration: BoxDecoration(
                          color: context.eventColors.actionPrimaryBg.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius: context.eventRadii.sm,
                        ),
                        alignment: Alignment.center,
                        child: isBusy
                            ? SizedBox(
                                width: 16.r,
                                height: 16.r,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.8,
                                  color: isDelete
                                      ? context.eventColors.statusDangerFg
                                      : context.eventColors.actionPrimaryBg,
                                ),
                              )
                            : isDelete
                            ? PhosphorIcon(
                                PhosphorIconsBold.trash,
                                size: 22.r,
                                color: context.eventColors.statusDangerFg,
                              )
                            : PhosphorIcon(
                                PhosphorIconsBold.minus,
                                size: 22.r,
                                color: context.eventColors.actionPrimaryBg,
                              ),
                      ),
                    ),
                  ),

                  // Count
                  SizedBox(
                    width: 120.w,
                    child: Text(
                      quantity.toString(),
                      textAlign: TextAlign.center,
                      style: context.eventText.style(EventTextKind.bodyLgMedium).copyWith(color: context.eventColors.textPrimary),
                    ),
                  ),

                  // Plus
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: isBusy ? null : onAdd,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        margin: EdgeInsets.all(5.r),
                        decoration: BoxDecoration(
                          color: context.eventColors.actionPrimaryBg.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius: context.eventRadii.sm,
                        ),
                        alignment: Alignment.center,
                        child: isBusy
                            ? SizedBox(
                                width: 16.r,
                                height: 16.r,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.8,
                                  color: context.eventColors.actionPrimaryBg,
                                ),
                              )
                            : PhosphorIcon(
                                PhosphorIconsBold.plus,
                                size: 22.r,
                                color: context.eventColors.actionPrimaryBg,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Full-width pink Remove button (the card's, at footer size).
class _RemoveButton extends StatelessWidget {
  final AppLocalizations l10n;
  final bool isDark;
  final bool isLoading;
  final VoidCallback onPressed;

  const _RemoveButton({
    required this.l10n,
    required this.isDark,
    this.isLoading = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final pinkFg = context.eventColors.statusDangerFg;
    final pinkBg = context.eventColors.statusDangerBg;

    return CustomButton(
      text: l10n.cartRedemptionRemoveButton,
      isLoading: isLoading,
      onPressed: onPressed,
      buttonColor: pinkBg,
      textColor: pinkFg,
      loaderColor: pinkFg,
      borderColor: pinkFg,
    );
  }
}

/// Full-sheet shimmer while GET /tickets/:id loads (no pinned button).
class _TicketDetailLoading extends StatelessWidget {
  final bool isDark;
  const _TicketDetailLoading({required this.isDark});

  static Widget _bone({
    required Color base,
    required Color highlight,
    required Widget child,
  }) => Shimmer.fromColors(
    baseColor: base,
    highlightColor: highlight,
    child: child,
  );

  static Widget _rect(
    BuildContext context, {
    required double h,
    required double w,
  }) => Container(
    height: h.h,
    width: w == double.infinity ? double.infinity : w.w,
    decoration: BoxDecoration(
      color: context.eventColors.shimmerBase,
      borderRadius: context.eventRadii.sm,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final base = context.eventColors.shimmerBase;
    final highlight = context.eventColors.shimmerHighlight;
    final bg = context.eventColors.bgCanvas;

    return Container(
      color: bg,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bone(
              base: base,
              highlight: highlight,
              child: Container(
                height: 200.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.eventColors.shimmerBase,
                  borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 24, w: 200),
                  ),
                  SizedBox(height: 12.h),
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 14, w: double.infinity),
                  ),
                  SizedBox(height: 6.h),
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 14, w: 240),
                  ),
                  SizedBox(height: 20.h),
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 20, w: 80),
                  ),
                  SizedBox(height: 10.h),
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 14, w: 200),
                  ),
                  SizedBox(height: 24.h),
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 40, w: 160),
                  ),
                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error state with a Close button (as in MyTicketDetailSheet).
class _TicketDetailError extends StatelessWidget {
  final bool isDark;
  final String? message;
  const _TicketDetailError({required this.isDark, this.message});

  @override
  Widget build(BuildContext context) {
    final bg = context.eventColors.bgCanvas;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      color: bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(32.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsBold.warning,
                      size: 48.r,
                      color: context.eventColors.statusDangerFg,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      l10n.myTicketsFailedToLoadDetails,
                      style: context.eventText.style(EventTextKind.labelLg),
                      textAlign: TextAlign.center,
                    ),
                    if (message != null) ...[
                      SizedBox(height: 8.h),
                      Text(
                        message!,
                        style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16.w,
              8.h,
              16.w,
              16.h + AppSafeArea.bottomInset(context),
            ),
            child: SizedBox(
              height: 56.h,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: context.eventColors.borderFocus,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.md,
                  ),
                ),
                child: Text(
                  l10n.close,
                  style: context.eventText.style(EventTextKind.buttonLg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Button-sized shimmer while the cart loads.
class _ButtonShimmer extends StatelessWidget {
  final bool isDark;
  const _ButtonShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final base = context.eventColors.shimmerBase;
    final highlight = context.eventColors.shimmerHighlight;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        height: 48.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.eventColors.shimmerBase,
          borderRadius: context.eventRadii.md,
        ),
      ),
    );
  }
}
