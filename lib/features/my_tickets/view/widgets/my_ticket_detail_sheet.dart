import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/ticket/ticket_feature_model.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:fwz/features/my_tickets/model/my_tickets_feature_flags.dart';
import 'package:fwz/features/my_tickets/view/widgets/gift_ticket_sheet.dart';
import 'package:fwz/features/my_tickets/view/widgets/switch_ticket_sheet.dart';
import 'package:fwz/features/my_tickets/view/widgets/ticket_code_reveal_sheet.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_feature_row.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_sheet_parts.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_sponsors_widget.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

/// Owned-ticket detail sheet, loaded from GET /user-tickets/me/:id only (no
/// price, description or sponsors there, so those sections hide).
class MyTicketDetailSheet extends StatelessWidget {
  /// Underlying ticket id; kept for call sites, not used for fetching.
  final String ticketId;

  /// Owned ticket id: the fetch key, also used by the gift and switch flows.
  final String userTicketId;

  /// Giftable (status confirmed); decided by the caller.
  final bool isTransferable;

  /// Issued by a switch. Gates nothing; kept for call sites.
  final bool isSwitched;

  /// Received as a gift: hides the Gift row (no re-gifting).
  final bool isGifted;

  /// Called after a successful transfer; the sheet also closes itself.
  final VoidCallback? onTransferred;

  const MyTicketDetailSheet._({
    required this.ticketId,
    required this.userTicketId,
    required this.isTransferable,
    required this.isSwitched,
    required this.isGifted,
    this.onTransferred,
  });

  static Future<void> show(
    BuildContext context, {
    required String ticketId,
    required String userTicketId,
    required bool isTransferable,
    required bool isSwitched,
    required bool isGifted,
    VoidCallback? onTransferred,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.none,
      useSafeArea: false,
      builder: (_) => MyTicketDetailSheet._(
        ticketId: ticketId,
        userTicketId: userTicketId,
        isTransferable: isTransferable,
        isSwitched: isSwitched,
        isGifted: isGifted,
        onTransferred: onTransferred,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // 80% of the screen, below the top safe area; only the content scrolls.
    final maxHeight = math.min(
      media.size.height * 0.80,
      media.size.height - media.padding.top - 16.h,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: _MyTicketDetailBody(
        ticketId: ticketId,
        userTicketId: userTicketId,
        isTransferable: isTransferable,
        isSwitched: isSwitched,
        isGifted: isGifted,
        onTransferred: onTransferred,
      ),
    );
  }
}

// Body: owns the fetch
class _MyTicketDetailBody extends StatefulWidget {
  final String ticketId;
  final String userTicketId;
  final bool isTransferable;
  final bool isSwitched;
  final bool isGifted;
  final VoidCallback? onTransferred;

  const _MyTicketDetailBody({
    required this.ticketId,
    required this.userTicketId,
    required this.isTransferable,
    required this.isSwitched,
    required this.isGifted,
    this.onTransferred,
  });

  @override
  State<_MyTicketDetailBody> createState() => _MyTicketDetailBodyState();
}

class _MyTicketDetailBodyState extends State<_MyTicketDetailBody> {
  // Fetch state (one GET /user-tickets/me/:id call)
  UserTicketModel? _detail;
  bool _isLoading = true;
  String? _error;

  /// CODE feature currently being revealed (drives its spinner), or null.
  String? _revealingFeatureId;

  /// featureId to revealed code; cached so re-taps skip the reveal call.
  final Map<String, String> _revealedCodes = {};

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  /// Shows a CODE feature's code, revealing it first (POST .../reveal) unless
  /// already cached.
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
    if (_revealingFeatureId != null) return; // one reveal at a time

    setState(() => _revealingFeatureId = id);
    try {
      final code = await UserTicketRepository.instance.revealFeatureCode(
        userTicketId: widget.userTicketId,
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
      log.error('[MyTicketDetailSheet] reveal code failed', e, st);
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
      final detail = await UserTicketRepository.instance.getUserTicketDetail(
        widget.userTicketId,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
        // Seed the cache with codes the API already returned.
        for (final f in detail.features) {
          if (f.type == TicketFeatureType.code &&
              (f.code?.isNotEmpty ?? false)) {
            _revealedCodes[f.featureId] = f.code!;
          }
        }
      });
    } on DioException catch (e) {
      // A not-found here means the owned ticket itself is gone.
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final safeBottom = AppSafeArea.pinnedButtonBottomInset(context);

    if (_isLoading) {
      return _LoadingState(isDark: isDark);
    }

    if (_error != null || _detail == null) {
      return _ErrorState(
        isDark: isDark,
        safeBottom: safeBottom,
        message: _error,
      );
    }

    final detail = _detail!;
    final ticketInfo = detail.ticket;
    final eventDay = ticketInfo.eventDay;

    // Agenda from ticket.eventDay.agenda
    final agenda = eventDay.agenda
        .where((a) => a.activity.trim().isNotEmpty)
        .map((a) => TicketAgendaItem(time: a.time, title: a.activity))
        .toList();

    // No venue on this endpoint: best-effort lookup in the current event's
    // days, hidden when absent.
    final dayDetail = EventProvider.instance.fullDayDetail(eventDay.id);
    final dayVenue = dayDetail?.venue;

    final card = TicketCard(
      id: ticketInfo.id,
      eventName: ticketInfo.title,
      // Not sent by this endpoint; left empty so those sections hide.
      description: '',
      date: formatEventCardDate(
        eventDay.date,
        eventDay.startTime,
        eventDay.endTime,
      ),
      startDate: formatEventDateShort(eventDay.date),
      price: '',
      originalPrice: null,
      isEarlyBird: false,
      discountPercent: null,
      discountBannerText: null,
      coverImageUrl: ticketInfo.coverImage,
      tierTypeId: ticketInfo.ticketType.id,
      agenda: agenda,
      sponsors: const [],
      venueName: dayVenue?.name,
      venueMapLink: dayVenue?.mapLocation,
    );

    final bg = context.eventColorOr((p) => p.bgCanvas, fwz: () => context.appColors.background);

    // Fixed hero image; only the content below scrolls.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TicketSheetHero(card: card, bg: bg),
        Flexible(
          child: Container(
            width: double.infinity,
            color: bg,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 10.h),
              child: _CardContent(
                card: card,
                isDark: isDark,
                isTransferable: widget.isTransferable,
                isSwitched: widget.isSwitched,
                isGifted: widget.isGifted,
                features: detail.features,
                revealingFeatureId: _revealingFeatureId,
                revealedCodes: _revealedCodes,
                onFeatureTap: (f) => _onFeatureTap(context, f),
                onGiftTap: () => _openGiftSheet(context, card, detail),
                onSwitchTap: () => _openSwitchSheet(context, card, detail),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openSwitchSheet(
    BuildContext context,
    TicketCard card,
    UserTicketModel detail,
  ) async {
    final navigator = Navigator.of(context);
    // Single-active-event app: EventProvider holds the event id.
    final eventId = EventProvider.instance.event?.id ?? '';
    final ticketInfo = detail.ticket;

    final didSwitch = await SwitchTicketSheet.show(
      context,
      sourceUserTicketId: widget.userTicketId,
      sourceTicketId: ticketInfo.id,
      eventId: eventId,
      eventDayId: ticketInfo.eventDay.id,
      sourceTitle: ticketInfo.title,
      sourceTierName: ticketInfo.ticketType.title,
      sourceTierColorHex: ticketInfo.ticketType.iconColor,
      sourceDateLabel: ticketInfo.eventDay.date,
      // No price on this endpoint; the switch options call replaces it.
      sourcePrice: 0,
      currency: 'EGP',
    );

    if (didSwitch) {
      widget.onTransferred?.call();
      // Close the now-stale detail sheet.
      navigator.pop();
    }
  }

  Future<void> _openGiftSheet(
    BuildContext context,
    TicketCard card,
    UserTicketModel detail,
  ) async {
    final navigator = Navigator.of(context);
    final ticketInfo = detail.ticket;
    final tierTitle = ticketInfo.ticketType.title;
    final shortDate = formatEventDateShort(ticketInfo.eventDay.date);
    final tierAndDate = tierTitle.isNotEmpty
        ? '$tierTitle - $shortDate'
        : shortDate;

    final didTransfer = await GiftTicketSheet.show(
      context,
      userTicketId: widget.userTicketId,
      summary: GiftTicketSummary(
        eventName: card.eventName,
        tierAndDate: tierAndDate,
        // No price on this endpoint; left blank rather than "EGP 0".
        priceLabel: '',
        tierColor: ticketInfo.ticketType.color,
      ),
    );

    if (didTransfer) {
      widget.onTransferred?.call();
      // Close the now-stale detail sheet.
      navigator.pop();
    }
  }
}

class _CardContent extends StatelessWidget {
  final TicketCard card;
  final bool isDark;
  final bool isTransferable;
  final bool isSwitched;
  final bool isGifted;
  final List<UserTicketFeatureModel> features;
  final String? revealingFeatureId;
  final Map<String, String> revealedCodes;
  final ValueChanged<UserTicketFeatureModel> onFeatureTap;
  final VoidCallback onGiftTap;
  final VoidCallback onSwitchTap;

  const _CardContent({
    required this.card,
    required this.isDark,
    required this.isTransferable,
    required this.isSwitched,
    required this.isGifted,
    required this.features,
    required this.revealingFeatureId,
    required this.revealedCodes,
    required this.onFeatureTap,
    required this.onGiftTap,
    required this.onSwitchTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subText = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);
    // The Switch row always shows (eligibility is checked server-side); the
    // Gift row needs a transferable, non-gifted ticket and the feature flag.
    final showSwitchRow = true;
    final showGiftRow =
        isTransferable && !isGifted && MyTicketsFeatureFlags.giftFeatureEnabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          card.eventName,
          style: context.eventText.or(EventTextKind.titleLg, fwz: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 20.sp,
            height: 1.2,
          )),
        ),

        if (card.description.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Text(
            card.description,
            style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodySmall?.copyWith(
              color: subText,
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
              height: 1.55,
              letterSpacing: 0,
            ))?.copyWith(color: subText),
          ),
        ],

        if (card.agenda.isNotEmpty) ...[
          SizedBox(height: 18.h),
          Text(
            AppLocalizations.of(context)!.myTicketsAgendaLabel,
            style: context.eventText.or(EventTextKind.titleLg, fwz: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 20.sp,
            )),
          ),
          SizedBox(height: 10.h),
          TicketAgendaList(agenda: card.agenda, subText: subText),
        ],

        // Owned-ticket features (absent when empty)
        if (features.isNotEmpty) ...[
          SizedBox(height: 18.h),
          Text(
            AppLocalizations.of(context)!.ticketsDetailFeatures,
            style: context.eventText.or(EventTextKind.titleLg, fwz: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 20.sp,
            )),
          ),
          SizedBox(height: 10.h),
          OwnedTicketFeatureList(
            features: features,
            isDark: isDark,
            revealingFeatureId: revealingFeatureId,
            revealedCodes: revealedCodes,
            onFeatureTap: onFeatureTap,
          ),
        ],

        // Price row, skipped when no price is sent
        if (card.price.isNotEmpty) ...[
          _PriceRow(card: card, isDark: isDark, subText: subText),
          if (card.originalPrice != null) ...[
            SizedBox(height: 6.h),
            TicketSavingsText(card: card),
          ],
          SizedBox(height: 12.h),
        ] else
          SizedBox(height: 12.h),

        _DateRow(card: card, subText: subText),

        if (card.venueName != null) ...[
          SizedBox(height: 8.h),
          _VenueRow(
            venueName: card.venueName!,
            venueMapLink: card.venueMapLink,
            isDark: isDark,
          ),
        ],

        if (card.sponsors.isNotEmpty) ...[
          SizedBox(height: 10.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: TicketSponsorsGrid(
              sponsors: card.sponsors,
              isDark: isDark,
              logoHeight: 36,
              maxPerRow: 5,
            ),
          ),
        ],

        // "Manage This Ticket": inline rows (not a pinned button)
        if (showSwitchRow) ...[
          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.giftManageSectionLabel,
            style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodySmall?.copyWith(
              fontSize: 14.sp,
              color: subText,
            ))?.copyWith(color: subText),
          ),
          SizedBox(height: 10.h),
          if (showSwitchRow) ...[
            _SwitchRow(onTap: onSwitchTap),
            SizedBox(height: 10.h),
          ],
          if (showGiftRow) _GiftRow(onTap: onGiftTap),
        ],
        // Bottom safe padding for every ticket state.
        SizedBox(height: AppSafeArea.bottomInset(context) + 20.h),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final TicketCard card;
  final bool isDark;
  final Color subText;

  const _PriceRow({
    required this.card,
    required this.isDark,
    required this.subText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'EGP ${card.displayPrice}',
          style: context.eventText.or(EventTextKind.displayLg, fwz: theme.textTheme.headlineLarge?.copyWith(
            color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => theme.colorScheme.secondary),
            fontWeight: FontWeight.w900,
            fontSize: 36.sp,
          ))?.copyWith(color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => theme.colorScheme.secondary)),
        ),
        if (card.originalPrice != null) ...[
          SizedBox(width: 8.w),
          Text(
            'EGP ${card.displayOriginalPrice}',
            style: context.eventText.or(EventTextKind.bodyLg, fwz: theme.textTheme.bodyMedium?.copyWith(
              color: subText,
              fontSize: 15.sp,
              decoration: TextDecoration.lineThrough,
              decorationColor: subText,
            ))?.copyWith(color: subText, decoration: TextDecoration.lineThrough, decorationColor: subText),
          ),
        ],
      ],
    );
  }
}

class _DateRow extends StatelessWidget {
  final TicketCard card;
  final Color subText;
  const _DateRow({required this.card, required this.subText});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        PhosphorIcon(
          PhosphorIconsBold.calendarCheck,
          size: 18.r,
          color: context.eventColorOr((p) => p.textAccent, fwz: () => Theme.of(context).colorScheme.primary),
        ),
        SizedBox(width: 5.w),
        Text(
          card.date,
          style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodySmall?.copyWith(
            fontSize: 14.sp,
            color: subText,
            height: 1.4,
          ))?.copyWith(color: subText),
        ),
      ],
    );
  }
}

// Venue row
class _VenueRow extends StatelessWidget {
  final String venueName;
  final String? venueMapLink;
  final bool isDark;

  const _VenueRow({
    required this.venueName,
    required this.venueMapLink,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PhosphorIcon(
          PhosphorIconsBold.mapPin,
          size: 18.r,
          color: context.eventColorOr((p) => p.textAccent, fwz: () => Theme.of(context).colorScheme.primary),
        ),
        SizedBox(width: 5.w),
        Flexible(
          child: venueMapLink != null
              ? _VenueLink(name: venueName, url: venueMapLink!, isDark: isDark)
              : Text(
                  venueName,
                  style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodySmall?.copyWith(
                    color: context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted),
                    fontSize: 14.sp,
                    height: 1.6,
                  ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted)),
                ),
        ),
      ],
    );
  }
}

class _VenueLink extends StatelessWidget {
  final String name;
  final String url;
  final bool isDark;

  const _VenueLink({
    required this.name,
    required this.url,
    required this.isDark,
  });

  Future<void> _open() async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: _open,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              name,
              style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodySmall?.copyWith(
                fontSize: 14.sp,
                height: 1.6,
                decoration: TextDecoration.underline,
                decorationColor: context.eventColorOr((p) => p.textPrimary, fwz: () => theme.colorScheme.onPrimary),
                decorationThickness: 1.5,
              ))?.copyWith(decoration: TextDecoration.underline, decorationColor: context.eventColorOr((p) => p.textPrimary, fwz: () => theme.colorScheme.onPrimary), decorationThickness: 1.5),
            ),
          ),
          SizedBox(width: 6.w),
          Transform.flip(
            flipX: true,
            child: PhosphorIcon(
              PhosphorIconsFill.navigationArrow,
              size: 14,
              color: context.eventColorOr((p) => p.textAccent, fwz: () => Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }
}

// Loading state: each bone has its own Shimmer so the gaps stay solid.
class _LoadingState extends StatelessWidget {
  final bool isDark;

  const _LoadingState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final base = context.eventColorOr((p) => p.shimmerBase, fwz: () => context.appColors.shimmerBase);
    final highlight = context.eventColorOr((p) => p.shimmerHighlight, fwz: () => context.appColors.shimmerHighlight);
    final bg = context.eventColorOr((p) => p.bgCanvas, fwz: () => context.appColors.background);

    return Container(
      color: bg,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        // No top padding; the sheet's maxHeight already reserves it.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image bone
            _bone(
              base: base,
              highlight: highlight,
              child: Container(
                height: 200.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.eventColorOr(
                    (p) => p.shimmerBase,
                    fwz: () => Colors.white,
                  ),
                  borderRadius: context.eventRadii.topOr(
                    EventRadiusToken.xxl,
                    fwz: 24,
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 24, w: 200),
                  ),
                  SizedBox(height: 12.h),

                  // Description line 1
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 14, w: double.infinity),
                  ),
                  SizedBox(height: 6.h),

                  // Description line 2
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 14, w: 240),
                  ),
                  SizedBox(height: 20.h),

                  // Agenda header
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 20, w: 80),
                  ),
                  SizedBox(height: 10.h),

                  // Agenda item 1
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 14, w: 200),
                  ),
                  SizedBox(height: 6.h),

                  // Agenda item 2
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 14, w: 170),
                  ),
                  SizedBox(height: 24.h),

                  // Price
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 40, w: 160),
                  ),
                  SizedBox(height: 14.h),

                  // Date row
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 18, w: 180),
                  ),
                  SizedBox(height: 8.h),

                  // Venue row
                  _bone(
                    base: base,
                    highlight: highlight,
                    child: _rect(context, h: 18, w: 220),
                  ),
                  // Reserves the bottom safe area like the other states.
                  SizedBox(height: 32.h + AppSafeArea.bottomInset(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Wraps one bone in its own Shimmer.
  static Widget _bone({
    required Color base,
    required Color highlight,
    required Widget child,
  }) => Shimmer.fromColors(
    baseColor: base,
    highlightColor: highlight,
    child: child,
  );

  /// Solid white rectangle — the visible shimmer shape.
  static Widget _rect(
    BuildContext context, {
    required double h,
    required double w,
  }) => Container(
    height: h.h,
    width: w == double.infinity ? double.infinity : w.w,
    decoration: BoxDecoration(
      color: context.eventColorOr((p) => p.shimmerBase, fwz: () => Colors.white),
      borderRadius: context.eventRadii.or(EventRadiusToken.sm, fwz: 4),
    ),
  );
}

// Error state
class _ErrorState extends StatelessWidget {
  final bool isDark;
  final double safeBottom;
  final String? message;

  const _ErrorState({
    required this.isDark,
    required this.safeBottom,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = context.eventColorOr((p) => p.bgCanvas, fwz: () => context.appColors.background);

    return Container(
      color: bg,
      // No top padding, same as the other states.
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
                      color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => theme.colorScheme.error),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.myTicketsFailedToLoadDetails,
                      style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      )),
                      textAlign: TextAlign.center,
                    ),
                    if (message != null) ...[
                      SizedBox(height: 8.h),
                      Text(
                        message!,
                        style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                          color: context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted),
                        ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted)),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          // Close button, so a failed load has a way out
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, safeBottom + 16.h),
            child: SizedBox(
              height: 56.h,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: context.eventColorOr((p) => p.borderFocus, fwz: () => Theme.of(context).colorScheme.primary),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.close,
                  style: context.eventText.or(EventTextKind.buttonMd, fwz: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  )),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Switch and Gift rows: inline list rows with a 1px green border
class _SwitchRow extends StatelessWidget {
  final VoidCallback onTap;
  const _SwitchRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    // Same style as _GiftRow; only the icon and copy differ.
    final borderColor = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => context.appColors.accent);
    final titleColor = context.eventColorOr((p) => p.textAccent, fwz: () => Theme.of(context).colorScheme.primary);
    final subText = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            PhosphorIcon(
              PhosphorIconsBold.arrowsCounterClockwise,
              size: 28.r,
              color: titleColor,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.switchTicketButton,
                    style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                      color: titleColor,
                    ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => titleColor)),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    l10n.switchRowSubtitle,
                    style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      color: subText,
                    ))?.copyWith(color: subText),
                  ),
                ],
              ),
            ),
            PhosphorIcon(
              PhosphorIconsBold.caretRight,
              size: 20.r,
              color: titleColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _GiftRow extends StatelessWidget {
  final VoidCallback onTap;
  const _GiftRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final borderColor = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => context.appColors.accent);
    final titleColor = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => theme.colorScheme.secondary);
    final subText = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            PhosphorIcon(PhosphorIconsBold.gift, size: 28.r, color: titleColor),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.giftTicketButton,
                    style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                      color: titleColor,
                    ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => titleColor)),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    l10n.giftRowSubtitle,
                    style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      color: subText,
                    ))?.copyWith(color: subText),
                  ),
                ],
              ),
            ),
            PhosphorIcon(
              PhosphorIconsBold.caretRight,
              size: 20.r,
              color: titleColor,
            ),
          ],
        ),
      ),
    );
  }
}
