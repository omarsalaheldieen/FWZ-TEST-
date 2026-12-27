import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/features/raffles/model/raffle_display.dart';
import 'package:fwz/features/raffles/model/raffle_eligibility.dart';
import 'package:fwz/features/raffles/view/widgets/raffle_applied_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Home teaser raffle card (238 wide): art, time pill, title and one CTA.
/// Inactive dims the card; tier-locked dims the art.
class RaffleCard extends StatefulWidget {
  final RaffleModel raffle;

  /// Opens the detail sheet. Also the fallback action for any raffle the
  /// user can't currently enter.
  final VoidCallback onTap;

  static const double width = 238;

  const RaffleCard({super.key, required this.raffle, required this.onTap});

  @override
  State<RaffleCard> createState() => _RaffleCardState();
}

class _RaffleCardState extends State<RaffleCard> {
  bool _applying = false;

  RaffleModel get raffle => widget.raffle;

  Future<void> _apply() async {
    if (_applying) return;
    if (!AuthGate.ensure(context)) return;
    setState(() => _applying = true);
    try {
      final updated = await RafflesProvider.instance.apply(raffle.id);
      // Success: the shared "You're In!" sheet (its View button opens the
      // details)
      if (!mounted) return;
      // A repeat apply today gets the blue "already applied" sheet
      if (updated.wasAlreadyAppliedToday) {
        await showRaffleAlreadyAppliedSheet(context);
      } else {
        await showRaffleAppliedSheet(context, raffle: updated);
      }
    } on DioException catch (e) {
      // Not fail-soft: the user must know the entry failed
      if (!mounted) return;
      final inner = e.error;
      _showError(
        inner is AppError
            ? AppErrorMapper.map(inner, context)
            : AppErrorMapper.map(AppError(code: AppErrorCode.unknown), context),
      );
    } catch (_) {
      if (!mounted) return;
      _showError(
        AppErrorMapper.map(AppError(code: AppErrorCode.unknown), context),
      );
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  /// Mapped error in a SnackBar (a card has no VM to hold it).
  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = context.eventColors.textPrimary;

    // read, not watch: the parent section already watches this provider
    final userTickets = context.read<UserTicketsProvider>();
    final isLocked = raffle.isLockedFor(userTickets);
    // Inactive dims the whole card with only the Inactive badge (like
    // RaffleRowCard); the tier lock is moot then
    final isInactive = !raffle.isActive;
    // Before today's check-in, Apply/Scan fall back to View details
    final hasCheckedInToday = userTickets.hasAnyUsedTicketToday;

    // No Apply/Scan for an ended or windowless raffle
    final blockedByWindow = raffle.isEndedByDate || raffle.hasNoApplyWindow;

    // One time pill: Ended, Ends in or Opens in (see _timePillLabel)
    final timePillLabel = _timePillLabel(l10n);
    final canApply =
        raffle.canApplyNow &&
        !isLocked &&
        hasCheckedInToday &&
        !blockedByWindow;
    // Scan-only raffles (QR without join) get Scan; both allowed is Apply
    final canScan =
        !canApply &&
        raffle.isActive &&
        raffle.isOpen &&
        !isLocked &&
        hasCheckedInToday &&
        !raffle.hasEntered &&
        raffle.allowQr &&
        !raffle.allowJoin &&
        !blockedByWindow;
    // The "nothing to do" fallback; any entered state reads "Applied"
    final isViewDetailsOnly = !raffle.hasEntered && !canApply && !canScan;

    // The CTA is never hidden (ended raffles fall back to View details)
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: RaffleCard.width.w,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.eventColors.bgSurface,
          borderRadius: context.eventRadii.xl,
          border: Border.all(
            color: context.eventColors.borderDefault,
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            // Stack, so the inactive dim and badge can sit over the content
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Art
                SizedBox(
                  height: 120.h,
                  child: Stack(
                    children: [
                      Positioned.fill(child: _Art(raffle: raffle)),

                      if (isLocked && !isInactive)
                        Positioned.fill(
                          child: ColoredBox(
                            color: context.eventColors.bgCanvas.withValues(
                              alpha: 0.65,
                            ),
                          ),
                        ),

                      if (timePillLabel != null)
                        PositionedDirectional(
                          top: 10.h,
                          end: 10.w,
                          child: _Pill(
                            label: timePillLabel,
                            bg: MediaColors.scrim72,
                            fg: MediaColors.text,
                            icon: PhosphorIconsBold.clock,
                          ),
                        ),
                      if (isLocked && !isInactive)
                        Center(
                          child: _LockedTypesBox(
                            types: raffle.lockedBoxTicketTypes,
                          ),
                        ),
                    ],
                  ),
                ),

                // Text + CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(15.w, 14.h, 15.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        raffle.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.eventText.style(EventTextKind.titleLg).copyWith(color: ink),
                      ),
                      SizedBox(height: 5.h),
                      CustomButton(
                        // Every entered state reads "Applied"
                        text: raffle.hasEntered
                            ? l10n.raffleAppliedCta
                            : canApply
                            ? l10n.raffleApplyCta
                            : canScan
                            ? l10n.raffleScanShort
                            : l10n.raffleDetailsCta,
                        // Entered: greyed, not hidden, so card heights align
                        isEnabled: !raffle.hasEntered,
                        isLoading: _applying,
                        onPressed: canApply
                            ? _apply
                            : canScan
                            ? () => AuthGate.guard(
                                context,
                                () => context.push(AppRoutes.raffleScan),
                              )
                            : widget.onTap,
                        height: 35.h,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.sp,
                        padding: EdgeInsets.zero,
                        // View details: outlined, like the ticket card's
                        buttonColor: isViewDetailsOnly
                            ? Colors.transparent
                            : null,
                        borderColor: isViewDetailsOnly
                            ? context.eventColors.borderFocus
                            : null,
                        textColor: isViewDetailsOnly ? ink : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Inactive dim + badge (as in RaffleRowCard)
            if (isInactive)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: context.eventColors.bgCanvas.withValues(alpha: 0.65),
                  ),
                ),
              ),
            if (isInactive)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: _InactiveBadge(
                      label: l10n.raffleInactiveBadge,
                      bg: context.eventColors.statusDangerBg,
                      border: context.eventColors.statusDangerBorder,
                      fg: context.eventColors.statusDangerFg,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The one time pill: "Ended" (checked first), "Ends in X" while open,
  /// "Opens in X" when upcoming, else none.
  String? _timePillLabel(AppLocalizations l10n) {
    if (raffle.isEndedByDate) {
      return l10n.raffleEnded;
    }
    if (raffle.isOpen) {
      final remaining = raffleTimeRemaining(raffle.applyEndAt);
      if (remaining == null) return null;
      // The same "Ends in" wording as RaffleRowCard
      return l10n.raffleEndsIn(raffleDurationLabel(remaining, l10n));
    }
    if (raffle.isUpcoming) {
      final until = raffleTimeRemaining(raffle.applyStartAt);
      if (until == null) return null;
      return l10n.raffleOpensIn(raffleDurationLabel(until, l10n));
    }
    return null;
  }
}

/// Art: the raffle's flicker gradient (both colors needed; hasFlicker can
/// come with one) or the default, artwork contained, or a gift icon.
class _Art extends StatelessWidget {
  final RaffleModel raffle;

  const _Art({required this.raffle});

  @override
  Widget build(BuildContext context) {
    final url = raffle.thumbnail;
    final primary = raffle.flickerPrimaryColor;
    final secondary = raffle.flickerSecondaryColor;
    final colors = (primary != null && secondary != null)
        ? [primary, secondary]
        : context.eventColors.artGradient;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
          ),
        ),
        if (url != null && url.isNotEmpty)
          Padding(
            // 22, not PrizeCard's 35: this art block is shorter
            padding: EdgeInsets.all(22.r),
            child: AppNetworkImage(imageUrl: url, fit: BoxFit.contain),
          )
        else
          Center(
            child: PhosphorIcon(
              PhosphorIconsRegular.gift,
              size: 44.r,
              color: MediaColors.text70,
            ),
          ),
      ],
    );
  }
}

/// Padlock plus each eligible tier, like ActivationDiscoveryCard's box.
class _LockedTypesBox extends StatelessWidget {
  final List<RaffleTicketTypeRef> types;

  const _LockedTypesBox({required this.types});

  @override
  Widget build(BuildContext context) {

    return Container(
      constraints: BoxConstraints(maxWidth: 160.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: MediaColors.scrim72,
        border: Border.all(
          color: context.eventColors.borderDefault,
          width: 1.2,
        ),
        borderRadius: context.eventRadii.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsFill.lock,
            size: 14.r,
            color: context.eventColors.textPrimary,
          ),
          SizedBox(height: 3.h),
          for (final t in types)
            Padding(
              padding: EdgeInsets.only(top: 1.h),
              child: Text(
                t.title.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.eventText.style(EventTextKind.buttonSm).copyWith(color: context.eventColors.textPrimary),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const _Pill({
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            PhosphorIcon(
              icon!,
              size: 12.r,
              color: context.eventColors.textAccent,
            ),
            SizedBox(width: 4.w),
          ],
          Text(
            label,
            style: context.eventText.style(EventTextKind.labelMd).copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// Inactive badge copied from RaffleRowCard's pill (with the border ring),
/// not this file's time pill.
class _InactiveBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color border;
  final Color fg;

  const _InactiveBadge({
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: 1),
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(PhosphorIconsBold.xCircle, size: 10.r, color: fg),
          SizedBox(width: 4.w),
          Text(
            label,
            style: context.eventText.style(EventTextKind.badge).copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
