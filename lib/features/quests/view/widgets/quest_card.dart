import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/quest/quest_model.dart';
import 'package:fwz/features/quests/view/widgets/quest_scan_result_sheet.dart';
import 'package:fwz/features/quests/view/widgets/quests_style.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Quest row card: art tile, title and an action pill. Unclaimed quests
/// show no pill until today's check-in.
class QuestCard extends StatefulWidget {
  final QuestModel quest;
  final VoidCallback onTap;

  const QuestCard({super.key, required this.quest, required this.onTap});

  @override
  State<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<QuestCard> {
  bool _claiming = false;

  QuestModel get quest => widget.quest;

  Future<void> _claim() async {
    if (_claiming) return;
    if (!AuthGate.ensure(context)) return;
    setState(() => _claiming = true);
    try {
      await QuestsProvider.instance.claim(quest.id);
    } on DioException catch (e) {
      if (!mounted) return;
      final inner = e.error;
      // SCORE_PAUSED gets its own sheet; other failures get a snackbar
      if (inner is AppError && inner.code == AppErrorCode.scorePaused) {
        await showQuestClaimPausedSheet(context);
        return;
      }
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
      if (mounted) setState(() => _claiming = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;
    // read, not watch: QuestsPage already watches this provider
    final hasCheckedInToday = context
        .read<UserTicketsProvider>()
        .hasAnyUsedTicketToday;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: p.bgSurface,
          border: Border.all(color: p.borderDefault),
          borderRadius: context.eventRadii.xl,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ArtTile(quest: quest),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                quest.title.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: questsHeadline(context, size: 18),
              ),
            ),
            SizedBox(width: 12.w),
            _ActionPill(
              quest: quest,
              isBusy: _claiming,
              hasCheckedInToday: hasCheckedInToday,
              onScan: () async {
                if (!AuthGate.ensure(context)) return;
                // The scan path needs the quest id (passed as extra)
                final result = await context.push<bool>(
                  AppRoutes.questScan,
                  extra: quest.id,
                );
                // On success the provider already updated this quest
                if (result == true) return;
              },
              onClaim: _claim,
              claimLabel: l10n.questsClaimButton(quest.score),
              scanLabel: l10n.questsScanButton,
              claimedLabel: l10n.questsClaimedButton,
            ),
          ],
        ),
      ),
    );
  }
}

/// Content-width action pill (CustomButton would force full width).
class _ActionPill extends StatelessWidget {
  final QuestModel quest;
  final bool isBusy;
  final bool hasCheckedInToday;
  final VoidCallback onScan;
  final VoidCallback onClaim;
  final String scanLabel;
  final String claimLabel;
  final String claimedLabel;

  const _ActionPill({
    required this.quest,
    required this.isBusy,
    required this.hasCheckedInToday,
    required this.onScan,
    required this.onClaim,
    required this.scanLabel,
    required this.claimLabel,
    required this.claimedLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    if (quest.isClaimed) {
      return _Pill(
        label: claimedLabel,
        bg: Colors.transparent,
        fg: p.textDisabled,
        border: p.borderDefault,
      );
    }

    // No pill at all until the user has checked in today
    if (!hasCheckedInToday) {
      return const SizedBox.shrink();
    }

    if (quest.needsScan) {
      return _Pill(
        label: scanLabel,
        bg: p.actionPrimaryBg,
        fg: p.textOnPrimary,
        onTap: isBusy ? null : onScan,
        isBusy: isBusy,
      );
    }

    // isClaimable: COMPLETED, or a non-QR AVAILABLE quest
    return _Pill(
      label: claimLabel,
      bg: p.actionPrimaryBg,
      fg: p.textOnPrimary,
      icon: PhosphorIconsBold.lightning,
      onTap: isBusy ? null : onClaim,
      isBusy: isBusy,
    );
  }
}

/// 48×48 art tile on the shared art gradient: the thumbnail, or a skull
/// icon.
class _ArtTile extends StatelessWidget {
  final QuestModel quest;

  const _ArtTile({required this.quest});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    // Card tile prefers the dedicated thumbnail; falls back to the
    // full [image] when the API omits one.
    final url = quest.thumbnail;
    return ClipRRect(
      borderRadius: context.eventRadii.lg,
      child: Container(
        width: 48.r,
        height: 48.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: p.artGradient,
          ),
        ),
        child: (url != null && url.isNotEmpty)
            ? Padding(
                padding: EdgeInsets.all(6.r),
                child: AppNetworkImage(imageUrl: url, fit: BoxFit.cover),
              )
            : PhosphorIcon(
                PhosphorIconsBold.skull,
                size: 26.r,
                color: MediaColors.text.withValues(alpha: 0.7),
              ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final Color? border;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isBusy;

  const _Pill({
    required this.label,
    required this.bg,
    required this.fg,
    this.border,
    this.icon,
    this.onTap,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: BoxConstraints(minHeight: 33.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: context.eventRadii.md,
          border: border != null ? Border.all(color: border!, width: 1) : null,
        ),
        child: isBusy
            ? SizedBox(
                width: 16.r,
                height: 16.r,
                child: FwzSpinner(size: 16.r, color: fg),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: questsLabel(context, fg),
                  ),
                  if (icon != null) ...[
                    SizedBox(width: 4.w),
                    PhosphorIcon(icon!, size: 14.r, color: fg),
                  ],
                ],
              ),
      ),
    );
  }
}
