import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/sheets/scan_result_shell.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/data/models/entry_scan/entry_scan_result_model.dart';
import 'package:fwz/features/ticket_scan/model/entry_scan_reason_mapper.dart';
import 'package:fwz/features/ticket_scan/view_model/ticket_scan_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the result sheet (no swipe or tap-outside dismiss); completes on
/// Next Scan. The caller then calls [TicketScanViewModel.resetForNextScan].
Future<void> showScanResultSheet(
  BuildContext context, {
  required ScanFeedback feedback,
}) {
  return showModalBottomSheet(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ScanResultSheet(feedback: feedback),
  );
}

/// Entry scan result sheet: ripple icon, headline, detail card and Next
/// Scan.
class ScanResultSheet extends StatelessWidget {
  final ScanFeedback feedback;

  const ScanResultSheet({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSuccess = feedback.isSuccess;
    final result = feedback.result;

    final palette = ScanResultPalette.of(context, isSuccess: isSuccess);

    final String title;
    final String subtitle;
    if (isSuccess) {
      title = l10n.scanResultSuccessTitle;
      subtitle = l10n.scanAccessGranted;
    } else if (feedback.isRequestError) {
      // Mapped AppError message (e.g. EVENT_NOT_ACTIVE), else generic retry
      title = l10n.scanTitleUnknown;
      subtitle = feedback.message ?? l10n.scanReasonRequestError;
    } else {
      title = EntryScanReasonMapper.mapTitle(result?.reasonCode, context);
      subtitle = EntryScanReasonMapper.mapMessage(result?.reasonCode, context);
    }

    return ScanResultShell(
      isSuccess: isSuccess,
      title: title,
      subtitle: subtitle,
      card: isSuccess
          ? _SuccessCard(
              result: result!,
              barColor: palette.bar,
              cardBg: palette.cardBg,
              cardBorder: palette.cardBorder,
              labelColor: palette.label,
              valueColor: palette.value,
            )
          : feedback.isRequestError
          ? null
          : _FailureCard(
              reasonCode: result?.reasonCode,
              barColor: palette.bar,
              cardBg: palette.cardBg,
              cardBorder: palette.cardBorder,
              labelColor: palette.label,
              valueColor: palette.value,
            ),
    );
  }
}

/// Successful check-in details.
class _SuccessCard extends StatelessWidget {
  final EntryScanResultModel result;
  final Color barColor;
  final Color cardBg;
  final Color cardBorder;
  final Color labelColor;
  final Color valueColor;

  const _SuccessCard({
    required this.result,
    required this.barColor,
    required this.cardBg,
    required this.cardBorder,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ticket = result.userTicket;
    final ticketType = ticket?.ticket?.ticketType;

    // Backend tier color (e.g. "#15B0E8"), else brand green
    Color tierColor = AppColors.lightPrimary;
    if (ticketType?.iconColor != null) {
      final parsed = parseHexColor(ticketType!.iconColor!);
      if (parsed != null) tierColor = parsed;
    }
    final tierTextColor =
        ThemeData.estimateBrightnessForColor(tierColor) == Brightness.dark
        ? Colors.white
        : AppColors.lightText;

    return ScanResultCardShell(
      barColor: barColor,
      cardBg: cardBg,
      cardBorder: cardBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ScanResultDetailRow(
                      label: l10n.scanCardTicketLabel,
                      value: _shortTicketCode(ticket?.ticket?.id),
                      labelColor: labelColor,
                      valueColor: valueColor,
                    ),
                    SizedBox(height: 10.h),
                    ScanResultDetailRow(
                      label: l10n.scanCardHolderLabel,
                      value: result.user?.displayName ?? '—',
                      labelColor: labelColor,
                      valueColor: valueColor,
                    ),
                    SizedBox(height: 10.h),
                    ScanResultDetailRow(
                      label: l10n.scanCardPurchasedLabel,
                      value: _formatDate(ticket?.purchasedAt),
                      labelColor: labelColor,
                      valueColor: valueColor,
                    ),
                  ],
                ),
              ),
              if (ticketType != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: tierColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    ticketType.title.toUpperCase(),
                    style: TextStyle(
                      color: tierTextColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 10.sp,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1, color: valueColor.withValues(alpha: 0.15)),
          SizedBox(height: 10.h),
          Row(
            children: [
              Container(
                width: 6.r,
                height: 6.r,
                decoration: BoxDecoration(
                  color: barColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  l10n.scanCardFirstEntryLabel,
                  style: theme.textTheme.bodySmall?.copyWith(color: labelColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Failed scan details: a "possible reasons" list for NO_USER and
/// NO_TICKET, otherwise the specific reason.
class _FailureCard extends StatelessWidget {
  final String? reasonCode;
  final Color barColor;
  final Color cardBg;
  final Color cardBorder;
  final Color labelColor;
  final Color valueColor;

  const _FailureCard({
    required this.reasonCode,
    required this.barColor,
    required this.cardBg,
    required this.cardBorder,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showPossibleReasons = EntryScanReasonMapper.showsPossibleReasons(
      reasonCode,
    );

    return ScanResultCardShell(
      barColor: barColor,
      cardBg: cardBg,
      cardBorder: cardBorder,
      child: showPossibleReasons
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.scanCardPossibleReasonsLabel,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                _BulletLine(
                  text: l10n.scanPossibleReasonNotIssued,
                  color: valueColor,
                ),
                SizedBox(height: 6.h),
                _BulletLine(
                  text: l10n.scanPossibleReasonDamaged,
                  color: valueColor,
                ),
                SizedBox(height: 6.h),
                _BulletLine(
                  text: l10n.scanPossibleReasonCounterfeit,
                  color: valueColor,
                ),
              ],
            )
          : ScanResultDetailRow(
              label: l10n.scanCardReasonLabel,
              value: EntryScanReasonMapper.mapMessage(reasonCode, context),
              labelColor: labelColor,
              valueColor: valueColor,
            ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  final String text;
  final Color color;

  const _BulletLine({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '•  ',
          style: TextStyle(color: color, fontWeight: FontWeight.w900),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// "TKT-XXXX-XXXX" from the real ticket UUID.
String _shortTicketCode(String? id) {
  if (id == null || id.isEmpty) return '—';
  final clean = id.replaceAll('-', '').toUpperCase();
  if (clean.length < 8) return 'TKT-$clean';
  final a = clean.substring(0, 4);
  final b = clean.substring(4, 8);
  return 'TKT-$a-$b';
}

String _formatDate(String? iso) {
  if (iso == null) return '—';
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  return DateFormat('d MMM yyyy').format(parsed.toLocal());
}
