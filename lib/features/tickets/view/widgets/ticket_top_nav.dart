import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_filter_sheet.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Top bar above the scroll view: back, search (crossfades to the event
/// title and dates/venue once the hero scrolls away) and filter.
class TicketTopNav extends StatelessWidget {
  final ValueListenable<bool> heroGone;
  final TicketsModel model;
  final TicketsViewModel vm;
  final bool isDark;
  final TextEditingController searchController;
  final bool isFilterActive;

  const TicketTopNav({
    super.key,
    required this.heroGone,
    required this.model,
    required this.vm,
    required this.isDark,
    required this.searchController,
    required this.isFilterActive,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = context.eventColors.bgCanvas;

    return SizedBox(
      // 12h top + 44h row + 8h bottom
      height: (12.h + 44.h + 8.h).ceilToDouble(),
      child: ColoredBox(
        color: bgColor,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Back button
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 36.r, // slightly larger for tap target (≥ 44pt ideal)
                  height: 36.r,
                  decoration: BoxDecoration(
                    borderRadius: context.eventRadii.full,
                    border: Border.all(
                      color: context.eventColors.borderStrong,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: PhosphorIcon(
                      PhosphorIconsBold.arrowLeft,
                      size: 18.r,
                      color: context.eventColors.textPrimary,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 10.w),

              // Middle: search, or event info once the hero is gone
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: heroGone,
                  builder: (context, gone, _) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: gone
                          ? Align(
                              key: const ValueKey('event-info'),
                              alignment: Alignment.centerLeft,
                              child: _EventInfoMiddle(
                                model: model,
                                isDark: isDark,
                              ),
                            )
                          : _SearchField(
                              key: const ValueKey('search'),
                              controller: searchController,
                              vm: vm,
                              isDark: isDark,
                            ),
                    );
                  },
                ),
              ),

              SizedBox(width: 10.w),

              // Filter button
              _FilterButton(vm: vm, isDark: isDark, isActive: isFilterActive),
            ],
          ),
        ),
      ),
    );
  }
}

/// Event title and a "dates · venue" line, shown once the hero is gone.
class _EventInfoMiddle extends StatelessWidget {
  final TicketsModel model;
  final bool isDark;

  const _EventInfoMiddle({required this.model, required this.isDark});

  String get _subtitle {
    final parts = <String>[];
    if (model.eventDates.isNotEmpty) parts.add(model.eventDates);
    if (model.venue != null && model.venue!.isNotEmpty) {
      parts.add(model.venue!);
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title
        Text(
          model.eventTitle,
          style: context.eventText.style(EventTextKind.labelLg),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 3.h),
        // Dates · venue
        if (_subtitle.isNotEmpty)
          Text(
            _subtitle,
            style: context.eventText
                .style(EventTextKind.bodySm)
                .copyWith(color: subText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}

/// Search field (while the hero is visible).
class _SearchField extends StatefulWidget {
  final TextEditingController controller;
  final TicketsViewModel vm;
  final bool isDark;

  const _SearchField({
    super.key,
    required this.controller,
    required this.vm,
    required this.isDark,
  });

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  void _clear() {
    widget.controller.clear();
    widget.vm.updateSearchQuery('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    final placeholder = t.textTertiary;
    final hasText = widget.controller.text.isNotEmpty;

    return Container(
      height: 36.h,
      decoration: BoxDecoration(
        color: t.bgSurface,
        borderRadius: context.eventRadii.md,
        border: Border.all(color: t.borderDefault, width: 1),
      ),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Row(
        children: [
          PhosphorIcon(
            PhosphorIconsBold.magnifyingGlass,
            size: 18.r,
            color: placeholder,
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: TextField(
              controller: widget.controller,
              onChanged: (value) {
                widget.vm.updateSearchQuery(value);
                setState(() {});
              },
              style: context.eventText
                  .style(EventTextKind.bodyMd)
                  .copyWith(color: t.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: AppLocalizations.of(context)!.ticketsSearchHint,
                hintStyle: context.eventText
                    .style(EventTextKind.bodyMd)
                    .copyWith(color: placeholder),
              ),
            ),
          ),
          if (hasText)
            GestureDetector(
              onTap: _clear,
              child: Padding(
                padding: EdgeInsets.only(left: 4.w),
                child: PhosphorIcon(
                  PhosphorIconsBold.x,
                  size: 15.r,
                  color: placeholder,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Filter button with a red dot while filters are active.
class _FilterButton extends StatelessWidget {
  final TicketsViewModel vm;
  final bool isDark;
  final bool isActive;

  const _FilterButton({
    required this.vm,
    required this.isDark,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;

    return GestureDetector(
      onTap: () => TicketFilterSheet.show(context: context, vm: vm),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: t.bgSurface,
              borderRadius: context.eventRadii.full,
              border: Border.all(color: t.borderDefault, width: 1),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.funnel,
                size: 16.r,
                color: t.textPrimary,
              ),
            ),
          ),
          if (isActive)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 9.r,
                height: 9.r,
                // Brand dot with a page-coloured ring.
                decoration: BoxDecoration(
                  color: t.actionPrimaryBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.bgCanvas, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
