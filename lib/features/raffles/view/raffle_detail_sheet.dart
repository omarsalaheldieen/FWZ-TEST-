import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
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
import 'package:fwz/features/raffles/model/raffle_eligibility.dart';
import 'package:fwz/features/raffles/view/widgets/raffle_applied_sheet.dart';
import 'package:fwz/features/raffles/view_model/raffle_detail_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Peek artwork height and how much shows above the card (the rest tucks
/// under it), like ActivationDetailSheet.
const double _kPeekImageHeight = 200;
const double _kPeekVisibleHeight = 172;

/// Raffle details: artwork, how it works, prizes and a footer CTA.
/// Fetch and apply live in RaffleDetailViewModel.
class RaffleDetailSheet extends StatefulWidget {
  final String raffleId;

  const RaffleDetailSheet({super.key, required this.raffleId});

  static Future<void> show(BuildContext context, {required String raffleId}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // Both needed for the peek: the artwork paints outside the card
      clipBehavior: Clip.none,
      useSafeArea: false,
      builder: (_) => RaffleDetailSheet(raffleId: raffleId),
    );
  }

  @override
  State<RaffleDetailSheet> createState() => _RaffleDetailSheetState();
}

class _RaffleDetailSheetState extends State<RaffleDetailSheet> {
  late final RaffleDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = RaffleDetailViewModel(raffleId: widget.raffleId);
    _vm.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _vm.removeListener(_refresh);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (!AuthGate.ensure(context)) return;
    final error = await _vm.apply();
    if (!mounted || error == null) {
      // Success: close this sheet, then show the shared "You're In!" sheet
      if (!mounted) return;
      final updated = _vm.raffle;
      if (updated != null) {
        Navigator.of(context).pop();
        if (!mounted) return;
        // A repeat apply today gets its own sheet (as in raffle_card)
        if (updated.wasAlreadyAppliedToday) {
          await showRaffleAlreadyAppliedSheet(context);
        } else {
          await showRaffleAppliedSheet(context, raffle: updated);
        }
      }
      return;
    }
    // The VM returns the raw error; it's localized here
    final inner = error is DioException ? error.error : null;
    _showError(
      inner is AppError
          ? AppErrorMapper.map(inner, context)
          : AppErrorMapper.map(AppError(code: AppErrorCode.unknown), context),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    // watch, not read: this modal is its own tree and must repaint when a
    // check-in lands
    context.watch<UserTicketsProvider>();
    final media = MediaQuery.of(context);

    // 80% of the screen, never past the top safe area
    final maxTotalHeight = math.min(
      media.size.height * 0.80,
      media.size.height - media.padding.top - 16.h,
    );

    final raffle = _vm.raffle;
    final imageUrl = raffle?.displayImage;
    // Peek while loading (shimmer) and once loaded. Not on error.
    final showPeek = _vm.isLoading || (raffle != null && !_vm.hasError);
    final peekVisible = showPeek ? _kPeekVisibleHeight.h : 0.0;

    final card = Container(
      constraints: BoxConstraints(maxHeight: maxTotalHeight - peekVisible),
      clipBehavior: Clip.antiAlias,
      // Top-only border (clipped to the radius) traces the card's top curve
      decoration: BoxDecoration(
        color: context.eventColors.bgCanvas,
        border: Border(
          top: BorderSide(
            color: context.eventColors.borderDefault,
            width: 1.5.w,
          ),
        ),
        borderRadius: context.eventRadii.top(EventRadiusToken.xxxl),
      ),
      // top: false; the card's top sits under the artwork
      child: AppSafeArea(
        top: false,
        child: _vm.isLoading
            ? _buildShimmer()
            : (_vm.hasError || raffle == null)
            ? Padding(
                padding: EdgeInsets.all(24.r),
                child: Center(
                  child: Text(
                    AppLocalizations.of(context)!.rafflesEmpty,
                    style: context.eventText
                        .style(EventTextKind.bodyMd)
                        .copyWith(color: context.eventColors.textPrimary),
                  ),
                ),
              )
            : _buildContent(context, raffle, AppLocalizations.of(context)!),
      ),
    );

    if (!showPeek) return card;

    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: _kPeekImageHeight.h,
          // Rounded top corners on the peek image too
          child: ClipRRect(
            borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_vm.isLoading)
                  ShimmerBox(
                    width: double.infinity,
                    height: _kPeekImageHeight,
                    borderRadius: 0,
                  )
                else
                  // Gradient backdrop, artwork centered (like RaffleCard)
                  _HeroArt(raffle: raffle, imageUrl: imageUrl),

                // Close, on the artwork's top-end corner (above the card)
                if (!_vm.isLoading)
                  PositionedDirectional(
                    top: 14.h,
                    end: 14.w,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 30.r,
                        height: 30.r,
                        decoration: BoxDecoration(
                          color: MediaColors.scrim72,
                          borderRadius: context.eventRadii.full,
                          border: Border.all(
                            color: context.eventColors.borderStrong,
                            width: 1.2,
                          ),
                        ),
                        child: Center(
                          child: PhosphorIcon(
                            PhosphorIconsBold.x,
                            size: 15.r,
                            color: MediaColors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: peekVisible),
          child: card,
        ),
      ],
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: 240.w,
            height: 32.h,
            borderRadius: context.eventRadius.sm,
          ),
          SizedBox(height: 16.h),
          ShimmerBox(
            width: 120.w,
            height: 14.h,
            borderRadius: context.eventRadius.sm,
          ),
          SizedBox(height: 12.h),
          ShimmerBox(
            width: double.infinity,
            height: 60.h,
            borderRadius: context.eventRadius.sm,
          ),
          SizedBox(height: 20.h),
          ShimmerBox(
            width: double.infinity,
            height: 140.h,
            borderRadius: context.eventRadius.xl,
          ),
          SizedBox(height: 20.h),
          ShimmerBox(
            width: double.infinity,
            height: 52.h,
            borderRadius: context.eventRadius.md,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    RaffleModel raffle,
    AppLocalizations l10n,
  ) {
    final isLocked = raffle.isLockedFor(UserTicketsProvider.instance);
    // Like the row card: no footer before today's check-in or once closed;
    // entered and locked raffles still show theirs.
    final hasCheckedInToday =
        UserTicketsProvider.instance.hasAnyUsedTicketToday;
    // An ended or windowless raffle gets no button (entered ones still do)
    final blockedByWindow = raffle.isEndedByDate || raffle.hasNoApplyWindow;
    final canApply =
        raffle.canApplyNow &&
        !isLocked &&
        hasCheckedInToday &&
        !blockedByWindow;
    final canScan =
        raffle.isOpen &&
        raffle.allowQr &&
        !raffle.allowJoin &&
        hasCheckedInToday &&
        !blockedByWindow;
    // No footer for upcoming or ATTENDANCE raffles (nothing to tap)
    final showFooter =
        !raffle.isUpcoming &&
        raffle.type != RaffleType.attendance &&
        (raffle.hasEntered ||
            (!blockedByWindow && (isLocked || canApply || canScan)));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Scrollable body above a pinned footer
        Flexible(
          child: SingleChildScrollView(
            // A real bottom margin when there's no footer
            padding: EdgeInsets.fromLTRB(
              24.w,
              22.h,
              24.w,
              showFooter ? 8.h : 24.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  raffle.title,
                  style: context.eventText
                      .style(EventTextKind.displaySm)
                      .copyWith(color: context.eventColors.textPrimary),
                ),

                // How it works: server free text (howToWin), verbatim;
                // hidden when empty
                if ((raffle.howToWin ?? '').trim().isNotEmpty) ...[
                  SizedBox(height: 18.h),
                  _SectionLabel(l10n.raffleHowItWorks),
                  SizedBox(height: 10.h),
                  Text(
                    raffle.howToWin!.trim(),
                    style: context.eventText
                        .style(EventTextKind.bodyMd)
                        .copyWith(color: context.eventColors.textSecondary),
                  ),
                ],

                if (raffle.prizes.isNotEmpty) ...[
                  SizedBox(height: 20.h),
                  _SectionLabel(l10n.rafflePrizesTitle),
                  SizedBox(height: 10.h),
                  _PrizesCard(raffle: raffle),
                ],
              ],
            ),
          ),
        ),

        // Omitted from the tree, so no empty padding is left
        if (showFooter)
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 20.h),
            child: _Footer(
              raffle: raffle,
              isLocked: isLocked,
              hasCheckedInToday: hasCheckedInToday,
              blockedByWindow: blockedByWindow,
              isApplying: _vm.isApplying,
              onApply: _apply,
            ),
          ),
      ],
    );
  }
}

/// Footer CTA: a dimmed "Applied" once entered, Apply, Upgrade when
/// tier-locked (while the window is open), or Scan for QR-only raffles.
class _Footer extends StatelessWidget {
  final RaffleModel raffle;
  final bool isLocked;
  final bool hasCheckedInToday;
  final bool blockedByWindow;
  final bool isApplying;
  final VoidCallback onApply;

  const _Footer({
    required this.raffle,
    required this.isLocked,
    required this.hasCheckedInToday,
    required this.blockedByWindow,
    required this.isApplying,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Recomputed here with the same check-in and window gates
    final canApply =
        raffle.canApplyNow &&
        !isLocked &&
        hasCheckedInToday &&
        !blockedByWindow;

    if (raffle.hasEntered) {
      // Every entered state (applied, drawn, won, lost) reads "Applied"
      return CustomButton(
        text: l10n.raffleAppliedCta,
        isEnabled: false,
        height: 52,
        fontSize: 16,
      );
    }

    if (canApply) {
      return CustomButton(
        text: l10n.raffleApplyCta,
        isLoading: isApplying,
        onPressed: onApply,
        height: 52,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      );
    }

    // Tier-locked: an Upgrade CTA to the tickets page, like prizes
    if (isLocked) {
      // No Upgrade once the window is over: upgrading can't reopen it
      if (!blockedByWindow) return const _UpgradeButton();
    } else {
      // Scan-only raffles (QR without join) get a live Scan CTA; both
      // allowed already resolved to Apply above
      final canScan =
          raffle.isOpen &&
          raffle.allowQr &&
          !raffle.allowJoin &&
          hasCheckedInToday &&
          !blockedByWindow;
      if (canScan) {
        return CustomButton(
          text: l10n.raffleScanCta,
          icon: PhosphorIconsBold.qrCode,
          iconLeading: true,
          onPressed: () {
            if (!AuthGate.ensure(context)) return;
            Navigator.of(context).pop();
            context.push(AppRoutes.raffleScan);
          },
          height: 52,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        );
      }
    }

    // Defensive fallback: showFooter already excludes the other cases
    return const SizedBox.shrink();
  }
}

/// Prize list card (the same shell as ActivationDetailContent's cards),
/// rows split by dividers.
class _PrizesCard extends StatelessWidget {
  final RaffleModel raffle;

  const _PrizesCard({required this.raffle});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prizes = raffle.sortedPrizes;
    final subText = context.eventColors.textSecondary;
    final strongText = context.eventColors.textPrimary;
    final dividerColor = context.eventColors.borderSubtle;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 14.w, 4.h),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurfaceRaised,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: context.eventColors.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Counts units (totalPrizeQuantity), not prize rows
          Text(
            l10n.rafflePrizesAvailable(raffle.totalPrizeQuantity),
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: subText),
          ),
          SizedBox(height: 6.h),
          for (var i = 0; i < prizes.length; i++) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                children: [
                  Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: context.eventColors.bgPrimarySubtle,
                      borderRadius: context.eventRadii.md,
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        PhosphorIconsRegular.trophy,
                        size: 24.r,
                        color: context.eventColors.textAccent,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      prizes[i].name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText
                          .style(EventTextKind.labelLg)
                          .copyWith(color: strongText),
                    ),
                  ),
                  // Quantity, shown quietly and only when above 1
                  if (prizes[i].quantity > 1)
                    Text(
                      l10n.raffleQuantity(prizes[i].quantity),
                      style: context.eventText
                          .style(EventTextKind.labelMd)
                          .copyWith(color: subText),
                    ),
                ],
              ),
            ),
            // Divider between rows only — never trailing after the last.
            if (i != prizes.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: dividerColor.withValues(alpha: 0.7),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: context.eventText
          .style(EventTextKind.buttonSm)
          .copyWith(color: context.eventColors.textTertiary),
    );
  }
}

/// Live Upgrade CTA for a tier-locked raffle: pops the sheet and opens the
/// tickets page (as in PrizeDetailSheet).
class _UpgradeButton extends StatelessWidget {
  const _UpgradeButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CustomButton(
      text: l10n.prizesUpgradeButton,
      onPressed: () {
        Navigator.of(context).pop();
        context.push(AppRoutes.tickets);
      },
      height: 52,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    );
  }
}

/// Hero: the raffle's flicker gradient (or the default) with the artwork
/// contained, or a gift icon without an image.
class _HeroArt extends StatelessWidget {
  final RaffleModel? raffle;
  final String? imageUrl;

  const _HeroArt({required this.raffle, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final primary = raffle?.flickerPrimaryColor;
    final secondary = raffle?.flickerSecondaryColor;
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
        if (imageUrl != null && imageUrl!.isNotEmpty)
          Padding(
            // Larger inset than the card art (a taller block)
            padding: EdgeInsets.fromLTRB(30.w, 20.h, 30.w, 55.h),
            child: AppNetworkImage(imageUrl: imageUrl!, fit: BoxFit.contain),
          )
        else
          Center(
            child: PhosphorIcon(
              PhosphorIconsRegular.gift,
              size: 64.r,
              color: MediaColors.text70,
            ),
          ),
      ],
    );
  }
}
