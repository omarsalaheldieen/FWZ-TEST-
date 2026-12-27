import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/model/activation_eligibility.dart';
import 'package:fwz/features/activations/view/widgets/activation_detail_content.dart';
import 'package:fwz/features/activations/view/widgets/activation_detail_shimmer.dart';
import 'package:fwz/features/activations/view/widgets/activation_join_pill.dart';
import 'package:fwz/features/activations/view_model/activation_detail_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

// Peek image height and how much of it shows above the card
const double _kPeekImageHeight = 193;
const double _kPeekVisibleHeight = 165;

/// Activation detail bottom sheet: the photo peeks above the card, and the
/// Join button is pinned below the scrolling content.
class ActivationDetailSheet extends StatelessWidget {
  final String activationId;

  const ActivationDetailSheet._({required this.activationId});

  static Future<void> show(
    BuildContext context, {
    required String activationId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.none,
      useSafeArea: false,
      builder: (_) => ActivationDetailSheet._(activationId: activationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // At most 80% of the screen, below the top safe area.
    final maxTotalHeight = math.min(
      media.size.height * 0.80,
      media.size.height - media.padding.top - 16.h,
    );

    return _SheetBody(
      activationId: activationId,
      maxTotalHeight: maxTotalHeight,
    );
  }
}

class _SheetBody extends StatefulWidget {
  final String activationId;
  final double maxTotalHeight;
  const _SheetBody({required this.activationId, required this.maxTotalHeight});

  @override
  State<_SheetBody> createState() => _SheetBodyState();
}

class _SheetBodyState extends State<_SheetBody> {
  late final ActivationDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ActivationDetailViewModel(activationId: widget.activationId);
    _vm.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _vm.removeListener(_refresh);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = context.eventColors.bgCanvas;
    // Rebuilds on every participation change — queue position, status,
    // and in-flight join/leave all live-update the pinned footer.
    final participation = context.watch<ParticipationProvider>();
    final isJoinedHere = participation.isActiveFor(widget.activationId);

    // Same ticket-tier lock the cards use; only once the data has loaded.
    final userTickets = context.watch<UserTicketsProvider>();
    final isLocked =
        _vm.hasData &&
        _vm.activation != null &&
        _vm.activation!.isActive &&
        _vm.activation!.isLockedFor(userTickets);

    // No ticket used today: no Join CTA at all (exclusive with isLocked).
    final hasCheckedInToday = userTickets.hasAnyUsedTicketToday;

    // Peek while loading, or once loaded with an image (never on error).
    final imageUrl = _vm.activation?.displayImage;
    final showPeek = _vm.isLoading || (_vm.hasData && imageUrl != null);
    final peekVisible = showPeek ? _kPeekVisibleHeight.h : 0.0;
    final cardMaxHeight = widget.maxTotalHeight - peekVisible;

    final cardTopRadius = context.eventRadii.value(EventRadiusToken.xxxl);
    // Top-only coloured border: a non-uniform Border clipped to the rounded
    // shape follows the curve (same as the ticket tier sections).
    final card = Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: context.eventColors.borderDefault,
            width: 1.5.w,
          ),
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(cardTopRadius),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      constraints: BoxConstraints(maxHeight: cardMaxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DragHandle(),
          Flexible(child: _buildContentBody(context)),
          if (_vm.hasData && _vm.activation != null)
            _PinnedJoinFooter(
              activation: _vm.activation!,
              // Queue position line, only while queued here
              queueNumber: isJoinedHere
                  ? participation.activeFor(widget.activationId)?.queueNumber
                  : null,
              isLocked: isLocked,
              hasCheckedInToday: hasCheckedInToday,
              bg: bg,
            ),
        ],
      ),
    );

    if (!showPeek) return card;

    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: _kPeekImageHeight.h,
          child: ClipRRect(
            borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _vm.isLoading
                    ? const ShimmerBox(
                        width: double.infinity,
                        height: _kPeekImageHeight,
                        borderRadius: 0,
                      )
                    : AppNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: ColoredBox(
                          color: context.eventColors.bgSurfaceRaised,
                        ),
                      ),
                // Featured/Bonus badges, once data has loaded
                if (_vm.hasData && _vm.activation != null)
                  Positioned(
                    top: 14.h,
                    left: 14.w,
                    child: Row(
                      children: [
                        if (_vm.activation!.isFeatured)
                          _DetailBadge(
                            label: AppLocalizations.of(
                              context,
                            )!.activationsFeaturedBadge,
                            bg: MediaColors.scrim72,
                            border: context.eventColors.statusInfoBorder,
                            fg: context.eventColors.statusInfoFg,
                            icon: PhosphorIconsFill.fire,
                          ),
                        if (_vm.activation!.isDoubled) ...[
                          SizedBox(width: 8.w),
                          _DetailBadge(
                            label: AppLocalizations.of(
                              context,
                            )!.activationsBonusBadge,
                            bg: MediaColors.scrim72,
                            border: context.eventColors.statusDangerBorder,
                            fg: context.eventColors.statusDangerFg,
                            icon: PhosphorIconsFill.lightning,
                          ),
                        ],
                      ],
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

  Widget _buildContentBody(BuildContext context) {
    if (_vm.isLoading) {
      return const ActivationDetailShimmer();
    }
    if (_vm.hasData && _vm.activation != null) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        child: ActivationDetailContent(activation: _vm.activation!),
      );
    }
    return _SheetErrorState(message: _vm.errorMessage, onRetry: _vm.retry);
  }
}

// Featured/Bonus badge pill over the peek image
class _DetailBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color border;
  final Color fg;
  final IconData icon;

  const _DetailBadge({
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: 1),
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 12.r, color: fg),
          SizedBox(width: 4.w),
          Text(
            label,
            style: context.eventText
                .style(EventTextKind.labelMd)
                .copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

// Drag handle
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: context.eventColors.bgSurfaceRaised,
          borderRadius: context.eventRadii.full,
        ),
      ),
    );
  }
}

// Pinned Join footer (outside the scrolling content)
class _PinnedJoinFooter extends StatelessWidget {
  final ActivationModel activation;
  final int? queueNumber;

  /// Ticket-tier locked: shows [_UpgradeButton] instead of the Join pill.
  final bool isLocked;

  /// False (and not locked): no CTA or queue text at all.
  final bool hasCheckedInToday;
  final Color bg;

  const _PinnedJoinFooter({
    required this.activation,
    required this.queueNumber,
    required this.isLocked,
    required this.hasCheckedInToday,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subText = context.eventColors.textSecondary;
    final safeBottom = AppSafeArea.pinnedButtonBottomInset(context);

    // Not checked in today: nothing in the footer's place.
    if (!isLocked && !hasCheckedInToday) {
      return Container(
        color: bg,
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, safeBottom),
        child: const SizedBox.shrink(),
      );
    }

    return Container(
      color: bg,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, safeBottom + 12.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Live queue position, only while queued here (never when locked)
          if (!isLocked && queueNumber != null)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Text(
                l10n.activationsInQueuePosition('$queueNumber'),
                style: context.eventText
                    .style(EventTextKind.bodySm)
                    .copyWith(color: subText),
              ),
            ),
          if (isLocked)
            const _UpgradeButton()
          else
            ActivationJoinPill(
              activation: activation,
              size: ActivationJoinPillSize.expanded,
            ),
        ],
      ),
    );
  }
}

/// Shown instead of the Join pill when the activation is ticket-tier locked:
/// pops the sheet and opens the tickets page (like Prizes and Raffles).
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

// Error state
class _SheetErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;
  const _SheetErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 48.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.warningCircle,
            size: 56.r,
            color: context.eventColors.statusDangerFg,
          ),
          SizedBox(height: 16.h),
          Text(
            l10n.activationsErrorTitle,
            style: context.eventText.style(EventTextKind.displayLg),
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            SizedBox(height: 8.h),
            Text(
              message!,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(color: subText),
              textAlign: TextAlign.center,
            ),
          ],
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.eventColors.stateHover,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: context.eventRadii.md,
                  side: BorderSide(color: context.eventColors.borderStrong),
                ),
              ),
              child: Text(
                l10n.activationsRetry,
                style: context.eventText
                    .style(EventTextKind.buttonLg)
                    .copyWith(color: context.eventColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
