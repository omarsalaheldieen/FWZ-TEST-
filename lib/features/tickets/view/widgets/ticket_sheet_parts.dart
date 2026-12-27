import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Sheet cover: image (placeholder on failure), discount badges, close
/// button and the rounded strip where the content overlaps it.
class TicketSheetHero extends StatelessWidget {
  final TicketCard card;

  /// Sheet background, painted on the overlap strip.
  final Color bg;

  const TicketSheetHero({super.key, required this.card, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Cover image
        Container(
          height: 200.h,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
            border: Border(
              left: BorderSide(
                color: context.eventColors.borderFocus,
                width: 2.w,
              ),
              right: BorderSide(
                color: context.eventColors.borderFocus,
                width: 2.w,
              ),
              top: BorderSide(
                color: context.eventColors.borderFocus,
                width: 2.w,
              ),
            ),
          ),
          child: ClipRRect(
            borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
            // AppNetworkImage: shares the image cache, so it paints at once
            child: AppNetworkImage(
              imageUrl: card.coverImageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 200.h,
              errorWidget: const _CoverPlaceholder(),
            ),
          ),
        ),

        // Badges + close button
        _ImageBadges(card: card),

        // Overlap strip: the content's rounded top edge over the image
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: 20.h,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
            ),
          ),
        ),
      ],
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.eventColors.bgSurfaceRaised,
      child: Center(
        child: PhosphorIcon(
          PhosphorIconsRegular.ticket,
          size: 56.r,
          color: context.eventColors.textSecondary,
        ),
      ),
    );
  }
}

class _ImageBadges extends StatelessWidget {
  final TicketCard card;

  const _ImageBadges({required this.card});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            top: 14.h,
            left: 14.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (card.isEarlyBird)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: context.eventColors.statusSuccessFg,
                      borderRadius: context.eventRadii.full,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PhosphorIcon(
                          PhosphorIconsBold.lightning,
                          size: 13.r,
                          color: context.eventColors.textOnStatus,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          card.discountBannerText?.isNotEmpty == true
                              ? card.discountBannerText!
                              : l10n.ticketsEarlyBird,
                          style: context.eventText
                              .style(EventTextKind.badge)
                              .copyWith(
                                color: context.eventColors.textOnStatus,
                              ),
                        ),
                      ],
                    ),
                  ),
                if (card.discountPercent != null) ...[
                  SizedBox(height: 6.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: context.eventColors.actionSecondaryFg,
                      borderRadius: context.eventRadii.full,
                    ),
                    child: Text(
                      '${card.discountPercent}% off',
                      style: context.eventText
                          .style(EventTextKind.labelMd)
                          .copyWith(color: context.eventColors.textOnSecondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            top: 14.h,
            right: 14.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 32.r,
                height: 32.r,
                decoration: BoxDecoration(
                  borderRadius: context.eventRadii.full,
                  border: Border.all(color: MediaColors.text, width: 1.w),
                ),
                child: Center(
                  child: PhosphorIcon(
                    PhosphorIconsBold.x,
                    size: 20.r,
                    color: MediaColors.text,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Agenda lines "08:00 AM  .  Title"; empty titles are skipped.
class TicketAgendaList extends StatelessWidget {
  final List<TicketAgendaItem> agenda;
  final Color subText;

  const TicketAgendaList({
    super.key,
    required this.agenda,
    required this.subText,
  });

  @override
  Widget build(BuildContext context) {
    final items = agenda.where((i) => i.title.trim().isNotEmpty).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: EdgeInsets.only(bottom: 1.h),
          child: RichText(
            text: TextSpan(
              style: context.eventText
                  .style(EventTextKind.bodySmLoose)
                  .copyWith(color: subText),
              children: [
                TextSpan(
                  text: formatEventTimeSpaced(item.time),
                  style: context.eventText
                      .style(EventTextKind.bodyMd)
                      .copyWith(color: context.eventColors.textSecondary),
                ),
                TextSpan(
                  text: '  .  ',
                  style: context.eventText
                      .style(EventTextKind.bodyMd)
                      .copyWith(color: context.eventColors.textSecondary),
                ),
                TextSpan(
                  text: item.title,
                  style: context.eventText
                      .style(EventTextKind.bodyMd)
                      .copyWith(color: context.eventColors.textSecondary),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// "Save EGP X with `<banner>`" under the price.
class TicketSavingsText extends StatelessWidget {
  final TicketCard card;
  const TicketSavingsText({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final saved = (card.originalPriceValue ?? 0) - card.priceValue;
    final savedStr = formatAmount(saved);
    final banner = card.discountBannerText?.isNotEmpty == true
        ? card.discountBannerText!
        : '${card.discountPercent ?? 0}% off';

    return Text(
      l10n.ticketsDetailSaveWith('EGP $savedStr', banner),
      style: context.eventText
          .style(EventTextKind.labelLg)
          .copyWith(color: context.eventColors.statusSuccessFg),
    );
  }
}
