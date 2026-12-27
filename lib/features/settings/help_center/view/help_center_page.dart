import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/help_center/model/help_center_model.dart';
import 'package:fwz/features/settings/help_center/view_model/help_center_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Help Center: quick contact actions and an expandable FAQ list.
class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HelpCenterViewModel(),
      child: const _HelpCenterView(),
    );
  }
}

class _HelpCenterView extends StatelessWidget {
  const _HelpCenterView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HelpCenterViewModel>();
    final ui = vm.getUiModel(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10.h),

                  TopActions(showBackButton: true, title: ui.pageTitle),

                  SizedBox(height: 25.h),

                  Text(
                    ui.quickActions,
                    style: context.eventText.or(EventTextKind.titleMd, fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 18.sp,
                    )),
                  ),

                  SizedBox(height: 15.h),

                  ...List.generate(ui.actions.length, (index) {
                    final action = ui.actions[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 15.h),
                      child: _QuickActionCard(action: action),
                    );
                  }),

                  SizedBox(height: 25.h),

                  Text(
                    ui.faqTitle,
                    style: context.eventText.or(EventTextKind.titleMd, fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 18.sp,
                    )),
                  ),

                  SizedBox(height: 15.h),

                  ...List.generate(ui.faqs.length, (index) {
                    final faq = ui.faqs[index];
                    final isExpanded = vm.expandedIndex == index;

                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: _FaqItem(
                        question: faq.question,
                        answer: faq.answer,
                        isExpanded: isExpanded,
                        onTap: () => vm.toggleFaq(index),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  final String question;
  final String answer;
  final bool isExpanded;
  final VoidCallback onTap;

  const _FaqItem({
    required this.question,
    required this.answer,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 14),
          border: Border.all(
            color: context.eventColorOr((p) => p.borderDefault, fwz: () => theme.colorScheme.outline).withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    question,
                    style: context.eventText.or(EventTextKind.bodyLgMedium, fwz: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    )),
                  ),
                ),
                Icon(
                  isExpanded
                      ? PhosphorIconsBold.caretUp
                      : PhosphorIconsBold.caretDown,
                ),
              ],
            ),
            if (isExpanded) ...[
              SizedBox(height: 10.h),
              Text(
                answer,
                style: context.eventText.or(EventTextKind.bodyLg, fwz: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.4,
                  color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer),
                ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final QuickActionModel action;

  const _QuickActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<HelpCenterViewModel>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    IconData icon;
    Color iconColor;
    Color bgColor;

    switch (action.type) {
      case 'chat':
        icon = PhosphorIconsBold.chatDots;
        iconColor = context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => isDark
            ? AppColors.pinkDarkDarkMode
            : AppColors.pinkDarkLightMode,
          );
        bgColor = context.eventColorOr(
            (p) => p.bgPrimarySubtle,
            fwz: () => isDark
            ? AppColors.pinkLightDarkMode
            : AppColors.pinkLightLightMode,
          );
        break;

      case 'email':
        icon = PhosphorIconsBold.envelopeSimple;
        iconColor = context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => isDark
            ? AppColors.blueDarkDarkMode
            : AppColors.blueDarkLightMode,
          );
        bgColor = context.eventColorOr(
            (p) => p.bgPrimarySubtle,
            fwz: () => isDark
            ? AppColors.blueLightDarkMode
            : AppColors.blueLightLightMode,
          );
        break;

      case 'discord':
        icon = PhosphorIconsBold.discordLogo;
        iconColor = context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => isDark ? AppColors.discordLogo : AppColors.discordLogo,
          );
        bgColor = context.eventColorOr(
            (p) => p.bgPrimarySubtle,
            fwz: () => isDark
            ? AppColors.discordBGDark.withValues(alpha: 0.1)
            : AppColors.discordBGLight,
          );
        break;

      default:
        icon = Icons.help_outline;
        iconColor = context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => theme.colorScheme.primary,
          );
        bgColor = context.eventColorOr(
          (p) => p.bgPrimarySubtle,
          fwz: () => theme.colorScheme.primary.withValues(alpha: 0.1),
        );
    }

    return GestureDetector(
      onTap: () => vm.handleQuickAction(action.type),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 16),
          border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => theme.colorScheme.outline)),
        ),
        child: Row(
          children: [
            Container(
              width: 50.r,
              height: 50.r,
              decoration: BoxDecoration(
                borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
                color: bgColor,
              ),
              child: Icon(icon, color: iconColor, size: 24.r),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    action.title,
                    style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    )),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    action.description,
                    style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w400,
                      color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer),
                    ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
