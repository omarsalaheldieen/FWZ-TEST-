import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Bottom sheet listing the event rules as bullets.
class EventRulesSheet extends StatelessWidget {
  final String rules;
  const EventRulesSheet({super.key, required this.rules});

  static Future<void> show(BuildContext context, {required String rules}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EventRulesSheet(rules: rules),
    );
  }

  /// Splits raw rules string into individual non-empty lines,
  /// stripping leading '- ' bullet prefix if present.
  List<String> get _lines => rules
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .map((l) => l.startsWith('- ') ? l.substring(2) : l)
      .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.eventColors;
    final sheetBg = t.bgCanvas;
    final borderColor = t.borderDefault;
    final textColor = t.textPrimary;
    final lines = _lines;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxxl),
        border: Border(
          top: BorderSide(color: borderColor.withValues(alpha: 0.4), width: 1),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 32.h,
      ),
      child: AppSafeArea(
        top: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
                decoration: BoxDecoration(
                  color: context.eventColors.textSecondary.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),

            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.eventRulesTitle,
                      style: context.eventText.style(EventTextKind.bodyMd),
                    ),
                  ),
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 28.r,
                      height: 28.r,
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.full,
                        border: Border.all(
                          width: 1,
                          color: context.eventColors.borderDefault,
                        ),
                      ),
                      child: Center(
                        child: PhosphorIcon(
                          PhosphorIconsBold.x,
                          size: 20.r,
                          color: context.eventColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),
            Divider(
              height: 1,
              thickness: 1,
              color: borderColor.withValues(alpha: 0.3),
            ),
            SizedBox(height: 16.h),

            // Rules list
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 8.h),
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: lines
                      .map(
                        (line) => Padding(
                          padding: EdgeInsets.only(bottom: 14.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Bullet dot
                              Padding(
                                padding: EdgeInsets.only(top: 7.h),
                                child: Container(
                                  width: 6.r,
                                  height: 6.r,
                                  decoration: BoxDecoration(
                                    color: t.textSecondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  line,
                                  style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: textColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
