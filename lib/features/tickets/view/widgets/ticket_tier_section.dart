import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_card_widget.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Collapsible tier (By Type) or day (By Day) section: header, description,
/// "Included" perks and the ticket cards.
class TicketTierSectionWidget extends StatefulWidget {
  final TicketTierSection tier;
  final TicketsViewModel vm;
  final bool isDark;

  const TicketTierSectionWidget({
    super.key,
    required this.tier,
    required this.vm,
    required this.isDark,
  });

  @override
  State<TicketTierSectionWidget> createState() =>
      _TicketTierSectionWidgetState();
}

class _TicketTierSectionWidgetState extends State<TicketTierSectionWidget> {
  @override
  Widget build(BuildContext context) {
    final tier = widget.tier;
    final vm = widget.vm;
    final isDark = widget.isDark;

    final isExpanded = vm.isExpandedById(tier.id);
    final t = context.eventColors;
    final subText = t.textSecondary;
    final isByDay = vm.isByDay;
    final borderColor = t.borderDefault;

    final tierColor =
        parseHexColor(tier.iconColor) ?? context.eventColors.textSecondary;
    // Day sections use the brand accent; tier sections their own colour.
    final stripeColor = isByDay ? t.actionPrimaryBg : tierColor;

    final iconWidget = isByDay
        ? PhosphorIcon(
            PhosphorIconsBold.calendarDots,
            size: 36.r,
            color: t.actionPrimaryBg,
          )
        : PhosphorIcon(PhosphorIconsFill.ticket, size: 36.r, color: tierColor);

    final allPerks = tier.perks;
    final hasDayDesc = tier.dayDescription?.isNotEmpty ?? false;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: t.bgSurface,
          border: Border(
            left: BorderSide(color: borderColor, width: 1),
            right: BorderSide(color: borderColor, width: 1),
            bottom: BorderSide(color: borderColor, width: 1),
          ),
          borderRadius: context.eventRadii.xxl,
        ),
        // Stripe on the same shape, so it covers the border at the corners
        foregroundDecoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: stripeColor, width: 10.h),
          ),
          borderRadius: context.eventRadii.xxl,
        ),
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.only(top: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            GestureDetector(
              onTap: () => vm.toggleExpanded(tier.id),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    iconWidget,
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tier.name,
                            style: context.eventText.style(
                              EventTextKind.titleLg,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (isByDay && tier.description.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: Text(
                                tier.description,
                                style: context.eventText
                                    .style(EventTextKind.bodySm)
                                    .copyWith(color: subText),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      child: PhosphorIcon(
                        PhosphorIconsRegular.caretDown,
                        size: 20.r,
                        color: subText,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Description + perks body
            if ((!isByDay && tier.description.isNotEmpty) ||
                (isByDay && hasDayDesc) ||
                allPerks.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // By Type: tier description with inline see more
                    if (!isByDay && tier.description.isNotEmpty)
                      _ExpandableText(
                        maxLines: 2,
                        text: tier.description,
                        style: context.eventText
                            .style(EventTextKind.bodyMd)
                            .copyWith(color: subText),
                        linkColor: tierColor,
                      ),
                    // By Day: event day description with inline see more
                    if (isByDay && hasDayDesc)
                      _ExpandableText(
                        text: tier.dayDescription!,
                        style: context.eventText
                            .style(EventTextKind.bodyMd)
                            .copyWith(color: subText),
                        linkColor: tierColor,
                      ),
                    // Perks
                    if (allPerks.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        AppLocalizations.of(context)!.ticketsIncludedLabel,
                        style: context.eventText
                            .style(EventTextKind.bodySm)
                            .copyWith(color: subText),
                      ),
                      SizedBox(height: 6.h),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topLeft,
                        // Keyed by tier id so a reused element doesn't
                        // carry another tier's expanded state.
                        child: TicketPerkPillsLine(
                          key: ValueKey(tier.id),
                          modules: allPerks,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            // Cards
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 280),
              crossFadeState: isExpanded
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Column(
                children: [
                  ...tier.cards.map(
                    (card) => Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                      child: TicketCardWidget(
                        card: card,
                        vm: vm,
                        isDark: isDark,
                        tierName: tier.name,
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                ],
              ),
              secondChild: const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text clamped to maxLines with an inline "...see more" (cut measured with
/// TextPainter); tapping the expanded text collapses it.
class _ExpandableText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Color? linkColor;
  final int maxLines;

  const _ExpandableText({
    required this.text,
    this.style,
    this.linkColor,
    this.maxLines = 3,
  });

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  // Only one recognizer needed -- collapse uses a plain GestureDetector.
  final TapGestureRecognizer _seeMoreTap = TapGestureRecognizer();

  @override
  void initState() {
    super.initState();
    _seeMoreTap.onTap = () => setState(() => _expanded = true);
  }

  @override
  void dispose() {
    _seeMoreTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = (widget.style ?? DefaultTextStyle.of(context).style)
        .copyWith(height: widget.style?.height ?? 1.5);
    final linkStyle = baseStyle.copyWith(fontWeight: FontWeight.w700);

    // Expanded: show all text, tap anywhere to collapse
    if (_expanded) {
      return GestureDetector(
        onTap: () => setState(() => _expanded = false),
        behavior: HitTestBehavior.opaque,
        child: Text(widget.text, style: baseStyle),
      );
    }

    // Collapsed: measure and cut inline
    return LayoutBuilder(
      builder: (context, constraints) {
        final dir = Directionality.of(context);

        // 1. Check if full text overflows maxLines
        final fullPainter = TextPainter(
          text: TextSpan(text: widget.text, style: baseStyle),
          maxLines: widget.maxLines,
          textDirection: dir,
        )..layout(maxWidth: constraints.maxWidth);

        // Fits in maxLines -- show plain Text, no toggle
        if (!fullPainter.didExceedMaxLines) {
          return Text(widget.text, style: baseStyle);
        }

        // 2. Measure "...see more" width
        const dots = '...';
        final moreLabel = AppLocalizations.of(context)!.ticketsSeeMore;
        final suffixPainter = TextPainter(
          text: TextSpan(
            style: baseStyle,
            children: [
              TextSpan(text: dots, style: baseStyle),
              TextSpan(text: moreLabel, style: linkStyle),
            ],
          ),
          maxLines: 1,
          textDirection: dir,
        )..layout(maxWidth: constraints.maxWidth);

        // 3. Find cut index: position at (width - suffix, last line midpoint)
        final lineH = fullPainter.preferredLineHeight;
        final lastLineMidY = lineH * (widget.maxLines - 1) + lineH / 2;
        final cutX = (constraints.maxWidth - suffixPainter.width).clamp(
          0.0,
          constraints.maxWidth,
        );

        final cutPos = fullPainter.getPositionForOffset(
          Offset(cutX, lastLineMidY),
        );
        final cutIdx = cutPos.offset.clamp(1, widget.text.length - 1);
        final visibleText = widget.text.substring(0, cutIdx).trimRight();

        // 4. Render: visibleText + "..." + "see more" (tappable)
        return RichText(
          text: TextSpan(
            style: baseStyle,
            children: [
              TextSpan(text: visibleText),
              TextSpan(text: dots, style: baseStyle),
              TextSpan(
                text: moreLabel,
                style: linkStyle,
                recognizer: _seeMoreTap,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The tier's "Included" pills on one line with a "+N" overflow pill;
/// expanded shows all plus a "-" pill.
class TicketPerkPillsLine extends StatefulWidget {
  /// Pill labels (see [TicketPerkPill.formatLabel]).
  final List<String> modules;
  final bool isDark;

  const TicketPerkPillsLine({
    super.key,
    required this.modules,
    required this.isDark,
  });

  @override
  State<TicketPerkPillsLine> createState() => _TicketPerkPillsLineState();
}

class _TicketPerkPillsLineState extends State<TicketPerkPillsLine> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final labels = widget.modules.map(TicketPerkPill.formatLabel).toList();

    // Expanded: all pills + "-" to collapse.
    if (_expanded) {
      return Wrap(
        spacing: 5.w,
        runSpacing: 6.h,
        children: [
          ...labels.map((l) => TicketPerkPill(label: l, isDark: isDark)),
          TicketPerkOverflowPill(
            label: '-',
            isDark: isDark,
            onTap: () => setState(() => _expanded = false),
          ),
        ],
      );
    }

    // Collapsed: measure and keep to one line.
    return LayoutBuilder(
      builder: (context, constraints) {
        final dir = Directionality.of(context);
        final scaler = MediaQuery.textScalerOf(context);
        // Must match TicketPerkPill's own text style exactly.
        final pillStyle = context.eventText.style(EventTextKind.bodyMd);

        // Pill box = text + 12.w horizontal padding each side + 1px border
        // each side (TicketPerkPill's Container metrics).
        double pillWidth(String label) {
          final tp = TextPainter(
            text: TextSpan(text: label, style: pillStyle),
            maxLines: 1,
            textDirection: dir,
            textScaler: scaler,
          )..layout();
          return tp.width + 24.w + 2;
        }

        final maxWidth = constraints.maxWidth;
        final spacing = 5.w;
        final widths = labels.map(pillWidth).toList();

        // Everything already fits on one line → no overflow pill.
        final total =
            widths.fold(0.0, (a, b) => a + b) + spacing * (widths.length - 1);
        if (total <= maxWidth) {
          return Wrap(
            spacing: 5.w,
            runSpacing: 6.h,
            children: labels
                .map((l) => TicketPerkPill(label: l, isDark: isDark))
                .toList(),
          );
        }

        // Fit as many pills as possible while reserving room for the "+N"
        // pill that counts whatever ends up hidden.
        var shown = 0;
        var used = 0.0;
        for (var i = 0; i < widths.length; i++) {
          final withThis = used + (i > 0 ? spacing : 0) + widths[i];
          final plusWidth = pillWidth('+${labels.length - (i + 1)}');
          if (withThis + spacing + plusWidth <= maxWidth) {
            used = withThis;
            shown = i + 1;
          } else {
            break;
          }
        }
        final hidden = labels.length - shown;

        return Wrap(
          spacing: 5.w,
          runSpacing: 6.h,
          children: [
            ...labels
                .take(shown)
                .map((l) => TicketPerkPill(label: l, isDark: isDark)),
            TicketPerkOverflowPill(
              label: '+$hidden',
              isDark: isDark,
              onTap: () => setState(() => _expanded = true),
            ),
          ],
        );
      },
    );
  }
}

/// One perk pill.
class TicketPerkPill extends StatelessWidget {
  final String label;
  final bool isDark;
  const TicketPerkPill({super.key, required this.label, required this.isDark});

  /// "SOME_MODULE" → "Some Module" for all-caps constants; other labels are
  /// shown as they are.
  static String formatLabel(String raw) {
    if (raw != raw.toUpperCase()) return raw;
    return raw
        .split('_')
        .map(
          (w) => w.isEmpty
              ? ''
              : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: t.stateHover,
        border: Border.all(color: t.borderDefault),
        borderRadius: context.eventRadii.sm,
      ),
      child: Text(label, style: context.eventText.style(EventTextKind.bodyMd)),
    );
  }
}

/// Tappable "+N" / "-" pill in the TicketPerkPill style.
class TicketPerkOverflowPill extends StatelessWidget {
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const TicketPerkOverflowPill({
    super.key,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: t.stateHover,
          border: Border.all(color: t.borderDefault),
          borderRadius: context.eventRadii.sm,
        ),
        child: Text(
          label,
          style: context.eventText.style(EventTextKind.bodyMd),
        ),
      ),
    );
  }
}
