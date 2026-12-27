import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/quest/quest_model.dart';
import 'package:fwz/features/quests/view/widgets/quest_scan_result_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Same peek numbers as RaffleDetailSheet.
const double _kPeekImageHeight = 200;
const double _kPeekVisibleHeight = 172;

Future<void> showQuestDescriptionSheet(
  BuildContext context, {
  required QuestModel quest,
}) {
  unawaited(AnalyticsService.logQuestOpened(questId: quest.id));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // Both needed for the peek: the artwork paints outside the card
    clipBehavior: Clip.none,
    useSafeArea: false,
    builder: (_) => _QuestDescriptionSheet(quest: quest),
  );
}

/// Quest details: peek artwork, scrollable text and a pinned footer
/// (none for unclaimed quests before today's check-in).
class _QuestDescriptionSheet extends StatefulWidget {
  final QuestModel quest;

  const _QuestDescriptionSheet({required this.quest});

  @override
  State<_QuestDescriptionSheet> createState() => _QuestDescriptionSheetState();
}

class _QuestDescriptionSheetState extends State<_QuestDescriptionSheet> {
  bool _busy = false;

  QuestModel get quest => widget.quest;

  Future<void> _claim() async {
    if (_busy) return;
    if (!AuthGate.ensure(context)) return;
    setState(() => _busy = true);
    try {
      await QuestsProvider.instance.claim(quest.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on DioException catch (e) {
      if (!mounted) return;
      final inner = e.error;
      // Same SCORE_PAUSED sheet as QuestCard, so both surfaces agree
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
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _scan() async {
    if (!AuthGate.ensure(context)) return;
    Navigator.of(context).pop();
    // The scan path needs the quest id
    await context.push<bool>(AppRoutes.questScan, extra: quest.id);
  }

  @override
  Widget build(BuildContext context) {
    // watch, not read: this modal is its own tree, so it must repaint
    // itself when a check-in lands
    final hasCheckedInToday = context
        .watch<UserTicketsProvider>()
        .hasAnyUsedTicketToday;
    final showFooter = quest.isClaimed || hasCheckedInToday;

    final media = MediaQuery.of(context);
    // 80% of the screen, never past the top safe area (as in the raffle
    // sheet)
    final maxTotalHeight = math.min(
      media.size.height * 0.80,
      media.size.height - media.padding.top - 16.h,
    );
    const peekVisible = _kPeekVisibleHeight;

    final card = Container(
      width: double.infinity,
      // The width above keeps the card full width with no footer
      constraints: BoxConstraints(maxHeight: maxTotalHeight - peekVisible.h),
      clipBehavior: Clip.antiAlias,
      // Top-only border, so the line traces the card's top curve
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
      // top: false; the card's top edge sits under the artwork
      child: AppSafeArea(top: false, child: _buildContent(context, showFooter)),
    );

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
                _HeroArt(quest: quest),

                // Close, on the artwork's top-end corner (above the card)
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
          padding: EdgeInsets.only(top: peekVisible.h),
          child: card,
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, bool showFooter) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      // stretch: full card width, so the text sits flush left
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Scrollable body above a pinned footer
        Flexible(
          child: SingleChildScrollView(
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
                  quest.title,
                  style: context.eventText
                      .style(EventTextKind.displaySm)
                      .copyWith(color: context.eventColors.textPrimary),
                ),
                if (quest.description.isNotEmpty) ...[
                  SizedBox(height: 14.h),
                  Text(
                    quest.description,
                    style: context.eventText
                        .style(EventTextKind.bodyMd)
                        .copyWith(color: context.eventColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (showFooter)
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 20.h),
            child: quest.isClaimed
                ? CustomButton(
                    text: l10n.questsClaimedButton,
                    isEnabled: false,
                    onPressed: null,
                    height: 52,
                    fontSize: 16,
                  )
                : quest.needsScan
                ? CustomButton(
                    text: l10n.questsScanButton,
                    onPressed: _scan,
                    height: 52,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  )
                : CustomButton(
                    text: l10n.questsClaimButton(quest.score),
                    isLoading: _busy,
                    onPressed: _claim,
                    height: 52,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
          ),
      ],
    );
  }
}

/// Hero: an orange-to-raised gradient with the artwork contained (never
/// cropped), or a skull icon without an image.
class _HeroArt extends StatelessWidget {
  final QuestModel quest;

  const _HeroArt({required this.quest});

  @override
  Widget build(BuildContext context) {
    final url = quest.image ?? quest.thumbnail;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: context.eventColors.artGradient,
            ),
          ),
        ),
        if (url != null && url.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(30.w, 20.h, 30.w, 55.h),
            child: AppNetworkImage(imageUrl: url, fit: BoxFit.contain),
          )
        else
          Center(
            child: PhosphorIcon(
              PhosphorIconsBold.skull,
              size: 64.r,
              color: MediaColors.text.withValues(alpha: 0.7),
            ),
          ),
      ],
    );
  }
}
