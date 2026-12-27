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

/// Raffles page row: art tile, details and, on the All tab, one action
/// button when the user can act. Inactive and locked rows are dimmed.
class RaffleRowCard extends StatefulWidget {
  final RaffleModel raffle;

  /// Opens the detail sheet.
  final VoidCallback onTap;

  /// Show the action button: true on All Raffles, false on My Raffles.
  final bool showTrailing;

  const RaffleRowCard({
    super.key,
    required this.raffle,
    required this.onTap,
    this.showTrailing = true,
  });

  @override
  State<RaffleRowCard> createState() => _RaffleRowCardState();
}

class _RaffleRowCardState extends State<RaffleRowCard> {
  bool _applying = false;

  RaffleModel get raffle => widget.raffle;

  Future<void> _apply() async {
    if (_applying) return;
    if (!AuthGate.ensure(context)) return;
    setState(() => _applying = true);
    try {
      final updated = await RafflesProvider.instance.apply(raffle.id);
      // Success: the shared "You're In!" sheet
      if (!mounted) return;
      // A repeat apply today gets its own sheet (as in raffle_card)
      if (updated.wasAlreadyAppliedToday) {
        await showRaffleAlreadyAppliedSheet(context);
      } else {
        await showRaffleAppliedSheet(context, raffle: updated);
      }
    } on DioException catch (e) {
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

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// The single action control, in precedence order; build() shows only
  /// Applied, Apply and Scan, so the rest are fallbacks.
  Widget _buildActionButton(AppLocalizations l10n) {
    final userTickets = context.read<UserTicketsProvider>();
    final isLocked = raffle.isLockedFor(userTickets);

    String label;
    IconData? icon;
    VoidCallback? onPressed;
    var enabled = false;

    if (raffle.hasEntered) {
      label = l10n.raffleAppliedCta;
    } else if (!raffle.isActive) {
      label = l10n.raffleClosed;
    } else if (isLocked) {
      // Wider two-line button (the 92w slot can't fit the text)
      return const _LockedRowButton();
    } else if (raffle.isUpcoming) {
      // Defensive: showButton excludes upcoming raffles
      label = l10n.raffleNotStarted;
      icon = PhosphorIconsBold.clock;
    } else if (raffle.canApplyNow) {
      label = l10n.raffleApplyCta;
      onPressed = _apply;
      enabled = true;
    } else if (raffle.isOpen && raffle.allowQr && !raffle.allowJoin) {
      // Scan-only raffle: the button opens the camera
      label = l10n.raffleScanShort;
      onPressed = () =>
          AuthGate.guard(context, () => context.push(AppRoutes.raffleScan));
      enabled = true;
    } else {
      label = l10n.raffleClosed;
    }

    return CustomButton(
      text: label,
      icon: icon,
      iconLeading: true,
      isEnabled: enabled,
      isLoading: _applying,
      onPressed: onPressed,
      height: 36,
      fontSize: 14,
      iconSize: 14,
      iconGap: 4,
      fontWeight: FontWeight.w600,
      padding: EdgeInsets.zero,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // read, not watch: RafflesPage already watches this provider
    final userTickets = context.read<UserTicketsProvider>();
    final isLocked = raffle.isLockedFor(userTickets);
    final isActive = raffle.isActive;

    // A button only for an entered raffle ("Applied") or a live Apply/Scan:
    // none when inactive, locked, upcoming, closed, without an entry method,
    // before today's check-in or outside the apply window.
    final isTerminalOutcome = raffle.hasEntered;
    final hasAnyEntryMethod = raffle.allowJoin || raffle.allowQr;
    final hasCheckedInToday = userTickets.hasAnyUsedTicketToday;
    final blockedByWindow = raffle.isEndedByDate || raffle.hasNoApplyWindow;
    final showButton =
        isTerminalOutcome ||
        (isActive &&
            !isLocked &&
            !raffle.isUpcoming &&
            raffle.isOpen &&
            !blockedByWindow &&
            hasAnyEntryMethod &&
            hasCheckedInToday);

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        // Intrinsic height (min 88): Arabic titles wrap taller
        constraints: BoxConstraints(minHeight: 88.h),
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _ArtTile(raffle: raffle),
                  SizedBox(width: 8.w),
                  Expanded(child: _TextColumn(raffle: raffle)),
                  if (widget.showTrailing && showButton) ...[
                    SizedBox(width: 8.w),
                    // 150w is for the (defensive) locked button
                    SizedBox(
                      width: isLocked ? 150.w : 92.w,
                      child: _buildActionButton(l10n),
                    ),
                  ],
                ],
              ),
            ),

            // Dim + state overlays (inactive wins over locked)
            if (!isActive || isLocked)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: context.eventColors.bgCanvas.withValues(alpha: 0.65),
                  ),
                ),
              ),

            if (!isActive)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: _Pill(
                      label: l10n.raffleInactiveBadge,
                      bg: context.eventColors.statusDangerBg,
                      border: context.eventColors.statusDangerBorder,
                      fg: context.eventColors.statusDangerFg,
                      icon: PhosphorIconsBold.xCircle,
                    ),
                  ),
                ),
              )
            else if (isLocked && raffle.ticketTypes.isNotEmpty)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: _LockedTypesBox(types: raffle.lockedBoxTicketTypes),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Title, a how-it-works line and the two meta chips.
class _TextColumn extends StatelessWidget {
  final RaffleModel raffle;

  const _TextColumn({required this.raffle});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          raffle.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.eventText.style(EventTextKind.labelLg).copyWith(color: context.eventColors.textPrimary),
        ),
        // One-line how-it-works teaser, only when howToWin has text
        if ((raffle.howToWin ?? '').trim().isNotEmpty) ...[
          SizedBox(height: 4.h),
          Text(
            '${l10n.raffleHowItWorks}...',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: context.eventColors.textTertiary),
          ),
        ],
        SizedBox(height: 4.h),
        Row(
          children: [
            _MetaChip(
              icon: PhosphorIconsRegular.gift,
              label: l10n.rafflePrizesCount(raffle.prizeCount),
            ),
            if (_timeLabel(l10n) != null) ...[
              SizedBox(width: 8.w),
              _MetaChip(
                icon: PhosphorIconsRegular.clockCountdown,
                label: _timeLabel(l10n)!,
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// "Ends in 3h" while open, "Opens in 2d" before, "Ended" once applyEndAt
  /// has passed; null with no window or nothing to count down to.
  String? _timeLabel(AppLocalizations l10n) {
    if (raffle.applyStartAt == null && raffle.applyEndAt == null) {
      return null;
    }
    if (raffle.isEndedByDate) {
      return l10n.raffleEnded;
    }
    final upcoming = raffle.isUpcoming;
    final d = raffleTimeRemaining(
      upcoming ? raffle.applyStartAt : raffle.applyEndAt,
    );
    if (d == null) return null;
    final unit = raffleDurationLabel(d, l10n);
    return upcoming ? l10n.raffleOpensIn(unit) : l10n.raffleEndsIn(unit);
  }
}

/// 44×44 art tile: the thumbnail on the raffle's gradient, or a gift icon.
class _ArtTile extends StatelessWidget {
  final RaffleModel raffle;

  const _ArtTile({required this.raffle});

  @override
  Widget build(BuildContext context) {
    final url = raffle.thumbnail;
    final primary = raffle.flickerPrimaryColor;
    final secondary = raffle.flickerSecondaryColor;
    final colors = (primary != null && secondary != null)
        ? [primary, secondary]
        : context.eventColors.artGradient;

    return ClipRRect(
      borderRadius: context.eventRadii.lg,
      child: SizedBox(
        width: 44.r,
        height: 44.r,
        child: (url != null && url.isNotEmpty)
            ? Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(6.w, 6.h, 6.w, 6.h),
                  child: AppNetworkImage(imageUrl: url, fit: BoxFit.cover),
                ),
              )
            : Stack(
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
                  Center(
                    child: PhosphorIcon(
                      PhosphorIconsRegular.gift,
                      size: 20.r,
                      color: MediaColors.text70,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Two-line disabled "requires an eligible ticket tier" button. Unused in
/// practice: showButton hides the button on locked rows.
class _LockedRowButton extends StatelessWidget {
  const _LockedRowButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bg = context.eventColors.bgSurfaceRaised;
    final fg = context.eventColors.textDisabled;

    return Container(
      height: 36.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PhosphorIcon(PhosphorIconsBold.lock, size: 12.r, color: fg),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              l10n.activationsReqTicketEligible,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.eventText.style(EventTextKind.badge).copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Padlock plus tier names, from ActivationGridCard's box (narrower).
class _LockedTypesBox extends StatelessWidget {
  final List<RaffleTicketTypeRef> types;

  const _LockedTypesBox({required this.types});

  @override
  Widget build(BuildContext context) {

    return Container(
      constraints: BoxConstraints(maxWidth: 130.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: MediaColors.scrim72,
        border: Border.all(color: context.eventColors.borderFocus, width: 1.5),
        borderRadius: context.eventRadii.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsFill.lock,
            size: 12.r,
            color: context.eventColors.textPrimary,
          ),
          for (final t in types)
            Text(
              t.title.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText.style(EventTextKind.badge).copyWith(color: context.eventColors.textPrimary),
            ),
        ],
      ),
    );
  }
}

/// ActivationGridCard's badge recipe, used for the Inactive badge.
class _Pill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color border;
  final Color fg;
  final IconData icon;

  const _Pill({
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
    required this.icon,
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
          PhosphorIcon(icon, size: 10.r, color: fg),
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

/// Meta chip: a primary icon and a muted label.
class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhosphorIcon(icon, size: 12.r, color: context.eventColors.textAccent),
        SizedBox(width: 4.w),
        Text(
          label,
          style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textSecondary),
        ),
      ],
    );
  }
}
