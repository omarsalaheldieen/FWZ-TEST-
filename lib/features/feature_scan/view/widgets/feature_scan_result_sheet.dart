import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/sheets/scan_result_shell.dart';
import 'package:fwz/data/models/feature_scan/feature_scan_result_model.dart';
import 'package:fwz/features/feature_scan/model/feature_scan_reason_mapper.dart';
import 'package:fwz/features/feature_scan/view_model/feature_scan_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the result sheet (no swipe dismiss); call
/// [FeatureScanViewModel.resetForNextScan] after it resolves.
Future<void> showFeatureScanResultSheet(
  BuildContext context, {
  required FeatureScanFeedback feedback,
}) {
  return showModalBottomSheet(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FeatureScanResultSheet(feedback: feedback),
  );
}

/// Feature scan result: ripple icon, headline, detail card, "Scan Next".
class FeatureScanResultSheet extends StatelessWidget {
  final FeatureScanFeedback feedback;

  const FeatureScanResultSheet({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSuccess = feedback.isSuccess;
    final result = feedback.result;

    final palette = ScanResultPalette.of(context, isSuccess: isSuccess);

    final String title;
    final String subtitle;
    if (isSuccess) {
      title = l10n.featureScanSuccessTitle;
      subtitle = l10n.featureScanAccessGranted;
    } else if (feedback.isRequestError) {
      title = l10n.featureScanTitleUnknown;
      subtitle = l10n.scanReasonRequestError;
    } else {
      title = FeatureScanReasonMapper.mapTitle(result?.reasonCode, context);
      subtitle = FeatureScanReasonMapper.mapMessage(
        result?.reasonCode,
        context,
      );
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
              result: result,
              barColor: palette.bar,
              cardBg: palette.cardBg,
              cardBorder: palette.cardBorder,
              labelColor: palette.label,
              valueColor: palette.value,
            ),
    );
  }
}

/// Detail card for a successful feature scan: holder, feature name, and
/// the attendee's remaining allowance for this specific feature.
class _SuccessCard extends StatelessWidget {
  final FeatureScanResultModel result;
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
    final remaining = result.remaining;

    return ScanResultCardShell(
      barColor: barColor,
      cardBg: cardBg,
      cardBorder: cardBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScanResultDetailRow(
            label: l10n.scanCardHolderLabel,
            value: result.user?.displayName ?? '\u2014',
            labelColor: labelColor,
            valueColor: valueColor,
          ),
          SizedBox(height: 10.h),
          ScanResultDetailRow(
            label: l10n.featureScanCardFeatureLabel,
            value: result.feature?.name ?? '\u2014',
            labelColor: labelColor,
            valueColor: valueColor,
          ),
          if (remaining != null) ...[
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
                Text(
                  '${l10n.featureScanCardRemainingLabel}: $remaining',
                  style: theme.textTheme.bodySmall?.copyWith(color: labelColor),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Failure card: one reason row (each code has a single clear meaning).
class _FailureCard extends StatelessWidget {
  final FeatureScanResultModel? result;
  final Color barColor;
  final Color cardBg;
  final Color cardBorder;
  final Color labelColor;
  final Color valueColor;

  const _FailureCard({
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
    return ScanResultCardShell(
      barColor: barColor,
      cardBg: cardBg,
      cardBorder: cardBorder,
      child: ScanResultDetailRow(
        label: l10n.scanCardReasonLabel,
        value: FeatureScanReasonMapper.mapMessage(result?.reasonCode, context),
        labelColor: labelColor,
        valueColor: valueColor,
      ),
    );
  }
}
