import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/prize/prize_selection_invalid_item.dart';
import 'package:fwz/features/prizes/model/prize_invalid_item_message.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// [prizeTitleFor] resolves titles, keeping this sheet provider-free.
Future<void> showPrizeSelectionInvalidSheet(
  BuildContext context, {
  required List<PrizeSelectionInvalidItem> items,
  required String Function(String prizeId) prizeTitleFor,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        _PrizeSelectionInvalidSheet(items: items, prizeTitleFor: prizeTitleFor),
  );
}

/// Per-item breakdown when the selection save is rejected
/// (prizeSelectionInvalid), e.g. a cap reached or stock gone mid-save.
class _PrizeSelectionInvalidSheet extends StatelessWidget {
  final List<PrizeSelectionInvalidItem> items;
  final String Function(String prizeId) prizeTitleFor;

  const _PrizeSelectionInvalidSheet({
    required this.items,
    required this.prizeTitleFor,
  });

  String _messageFor(PrizeSelectionInvalidItem item, AppLocalizations l10n) =>
      prizeInvalidItemMessage(item, prizeTitleFor(item.prizeId), l10n);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;

    return Container(
      decoration: BoxDecoration(
        color: p.bgCanvas,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
        border: Border(top: BorderSide(color: p.borderDefault)),
      ),
      constraints: BoxConstraints(maxHeight: 0.8.sh),
      padding: EdgeInsets.only(
        left: 24.w,
        right: 24.w,
        top: 12.h,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PrizesSheetHandle(),
              SizedBox(height: 24.h),
              PrizesMedallion(
                icon: PhosphorIconsRegular.warningCircle,
                accent: p.statusDangerFg,
                fill: p.statusDangerBg,
                border: p.statusDangerBorder,
              ),
              SizedBox(height: 16.h),
              Text(
                l10n.prizesSelectionInvalidTitle.toUpperCase(),
                textAlign: TextAlign.center,
                style: prizesHeadline(context, size: 22),
              ),
              SizedBox(height: 8.h),
              Text(
                l10n.prizesSelectionInvalidIntro,
                textAlign: TextAlign.center,
                style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: p.textSecondary),
              ),
              SizedBox(height: 16.h),

              for (final item in items) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: p.bgSurface,
                    border: Border.all(color: p.borderDefault),
                    borderRadius: context.eventRadii.md,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PhosphorIcon(
                        PhosphorIconsBold.warningCircle,
                        size: 16.r,
                        color: p.statusDangerFg,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _messageFor(item, l10n),
                          style: context.eventText.style(EventTextKind.bodySmLoose).copyWith(color: p.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
              ],

              SizedBox(height: 16.h),
              PrizesButton(
                text: l10n.prizesSelectionInvalidCloseButton,
                onPressed: () => Navigator.of(context).pop(),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}
