import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/utils/external_url.dart';
import 'package:fwz/data/models/banner/banner_model.dart';
import 'package:fwz/features/activations/view/activation_detail_sheet.dart';
import 'package:fwz/features/raffles/view/raffle_detail_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Decides what a banner tap opens (URL, entity or screen), shared by the
/// event page carousel and the events home hero.
abstract final class BannerActionRouter {
  /// Runs [banner]'s action; no-op when it isn't actionable.
  static Future<void> open(
    BuildContext context,
    BannerModel banner, {
    required VoidCallback onPrizes,
    required ValueChanged<String> onEvent,
    VoidCallback? beforeEventTarget,
  }) async {
    if (!banner.isActionable) return;

    switch (banner.actionType) {
      case BannerActionType.none:
        return;
      case BannerActionType.url:
        await openExternalUrl(banner.url!);
        return;
      case BannerActionType.entity:
        if (banner.entityTarget == BannerEntityTarget.event) {
          // Opens its own event: no other event to select first.
          onEvent(banner.targetId!);
          return;
        }
        beforeEventTarget?.call();
        _openEntity(context, banner, onPrizes);
        return;
      case BannerActionType.screen:
        if (banner.screenTarget == BannerScreenTarget.myTickets) {
          // Account-wide: no event needed.
          if (AuthGate.ensure(context)) context.push(AppRoutes.myTickets);
          return;
        }
        beforeEventTarget?.call();
        _openScreen(context, banner, onPrizes);
        return;
    }
  }

  /// Opens the entity's detail by id. Ticket and prize have no id-only entry
  /// point yet, so they fall back to their listing.
  static void _openEntity(
    BuildContext context,
    BannerModel banner,
    VoidCallback onPrizes,
  ) {
    final id = banner.targetId!;
    switch (banner.entityTarget!) {
      case BannerEntityTarget.event:
        // Handled in open() before any event selection.
        return;
      case BannerEntityTarget.activation:
        ActivationDetailSheet.show(context, activationId: id);
        return;
      case BannerEntityTarget.raffle:
        RaffleDetailSheet.show(context, raffleId: id);
        return;
      case BannerEntityTarget.ticket:
        // TODO(backend/deep-link): TicketDetailSheet needs a full TicketCard;
        // falls back to the Tickets list.
        context.push(AppRoutes.tickets);
        return;
      case BannerEntityTarget.prize:
        // TODO(backend/deep-link): showPrizeDetailSheet needs a full
        // PrizeModel; falls back to the Prizes tab.
        onPrizes();
        return;
    }
  }

  static void _openScreen(
    BuildContext context,
    BannerModel banner,
    VoidCallback onPrizes,
  ) {
    switch (banner.screenTarget!) {
      case BannerScreenTarget.tickets:
        context.push(AppRoutes.tickets);
        return;
      case BannerScreenTarget.activations:
        context.push(AppRoutes.activations);
        return;
      case BannerScreenTarget.raffles:
        context.push(AppRoutes.raffles);
        return;
      case BannerScreenTarget.leaderboard:
        context.push(AppRoutes.leaderboard);
        return;
      case BannerScreenTarget.quests:
        context.push(AppRoutes.quests);
        return;
      case BannerScreenTarget.prizes:
        onPrizes();
        return;
      case BannerScreenTarget.myTickets:
        // Handled in open() before any event selection.
        return;
    }
  }
}
