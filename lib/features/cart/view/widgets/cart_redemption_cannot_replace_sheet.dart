import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:fwz/features/cart/model/cart_model.dart';
import 'package:fwz/features/my_tickets/view/widgets/switch_current_ticket_card.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Code can't be applied" sheet: the owned ticket (self-loaded via
/// GET /tickets/:id) plus a reason card. The 422 carries only IDs.
class CartRedemptionCannotReplaceSheet extends StatefulWidget {
  final CartCannotReplaceInfo info;
  final String currency;

  const CartRedemptionCannotReplaceSheet._({
    required this.info,
    required this.currency,
  });

  static Future<void> show(
    BuildContext context, {
    required CartCannotReplaceInfo info,
    required String currency,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          CartRedemptionCannotReplaceSheet._(info: info, currency: currency),
    );
  }

  @override
  State<CartRedemptionCannotReplaceSheet> createState() =>
      _CartRedemptionCannotReplaceSheetState();
}

class _CartRedemptionCannotReplaceSheetState
    extends State<CartRedemptionCannotReplaceSheet> {
  BrowseTicketModel? _ownedTicket;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final ticket = await UserTicketRepository.instance.getTicketById(
        widget.info.ownedTicketId,
      );
      if (!mounted) return;
      setState(() {
        _ownedTicket = ticket;
        _isLoading = false;
      });
    } catch (_) {
      // Fail open: skip the preview and show only the reason card.
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  // Date/tier helpers (same as CartRedemptionConfirmSheet's)

  static String _shortDate(String? date) {
    if (date == null || date.isEmpty) return '';
    final dt = DateTime.tryParse(date);
    if (dt == null) return date;
    return formatDateShort(dt);
  }

  static String _tierAndDate(String? type, String? date) {
    final d = _shortDate(date);
    if (type == null || type.isEmpty) return d;
    if (d.isEmpty) return type;
    return '$type - $d';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final ticket = _ownedTicket;

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
      decoration: BoxDecoration(
        color: context.eventColors.bgCanvas,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxxl),
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: context.eventColors.borderDefault,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    l10n.cartRedemptionCannotReplaceTitle,
                    style: context.eventText
                        .style(EventTextKind.titleLg)
                        .copyWith(color: p.textPrimary),
                  ),
                ),
                SizedBox(width: 12.w),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32.r,
                    height: 32.r,
                    decoration: BoxDecoration(
                      borderRadius: context.eventRadii.full,
                      border: Border.all(
                        color: context.eventColors.borderDefault,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      PhosphorIconsBold.x,
                      size: 16.r,
                      color: context.eventColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            if (_isLoading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: const Center(child: CircularProgressIndicator()),
              )
            else if (ticket != null) ...[
              SwitchCurrentTicketCard(
                title: ticket.title,
                priceDisplay: ticket.effectivePrice,
                currency: widget.currency,
                tierAndDate: _tierAndDate(
                  ticket.ticketType?.title,
                  ticket.eventDay?.date,
                ),
                tierColor:
                    ticket.ticketType?.color ?? context.eventColors.textAccent,
              ),
              SizedBox(height: 16.h),
            ],
            _CannotReplaceReasonCard(
              title: l10n.cartRedemptionCannotReplaceReasonTitle,
              body: l10n.cartRedemptionCannotReplaceReasonBody,
            ),
            SizedBox(height: 20.h),
            CustomButton(
              text: l10n.cartRedemptionCannotReplaceGotIt,
              onPressed: () => Navigator.of(context).pop(),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

// Error-toned reason card (like the confirm sheet's _InfoNote, in red)
class _CannotReplaceReasonCard extends StatelessWidget {
  final String title;
  final String body;

  const _CannotReplaceReasonCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    final cardBg = p.statusDangerBg;
    final borderColor = p.statusDangerFg;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: borderColor.withValues(alpha: 0.5)),
        borderRadius: context.eventRadii.xl,
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.15),
            spreadRadius: 4,
            blurRadius: 1,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: borderColor.withValues(alpha: 0.15),
              borderRadius: context.eventRadii.md,
            ),
            alignment: Alignment.center,
            child: PhosphorIcon(
              PhosphorIconsBold.xCircle,
              size: 22.r,
              color: borderColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.eventText
                      .style(EventTextKind.labelLg)
                      .copyWith(color: borderColor),
                ),
                SizedBox(height: 4.h),
                Text(
                  body,
                  style: context.eventText
                      .style(EventTextKind.bodySmLoose)
                      .copyWith(color: borderColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
