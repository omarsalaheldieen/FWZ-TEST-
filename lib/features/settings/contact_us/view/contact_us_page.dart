import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/contact_us/model/contact_us_model.dart';
import 'package:fwz/features/settings/contact_us/view_model/contact_us_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Contact Us: one tile per channel (live chat, email, Discord), opened
/// through ContactService.
class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ContactUsViewModel(),
      child: const _ContactUsView(),
    );
  }
}

class _ContactUsView extends StatelessWidget {
  const _ContactUsView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ContactUsViewModel>();
    final ui = vm.getUiModel(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final border = context.eventColorOr((p) => p.borderDefault, fwz: () => isDark
        ? AppColors.darkBorderColor
        : AppColors.lightBorderColor);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),

              // Top navigation
              TopActions(showBackButton: true, title: ui.pageTitle),
              SizedBox(height: 5.h),

              SizedBox(height: 20.h),

              // Option tiles
              ...ui.options.map(
                (option) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _ContactOptionTile(
                    option: option,
                    border: border,
                    isDark: isDark,
                    isLoading: vm.isLoading && vm.activeType == option.type,
                    onTap: () => vm.handleOption(option.type, context),
                  ),
                ),
              ),

              // Error message
              if (vm.error != null) ...[
                SizedBox(height: 16.h),
                Text(
                  vm.error!,
                  style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                    color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => theme.colorScheme.error),
                  ))?.copyWith(color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => theme.colorScheme.error)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Option tile: rounded icon square (spinner while opening), title, subtitle.
class _ContactOptionTile extends StatelessWidget {
  final ContactOptionModel option;
  final Color border;
  final bool isDark;
  final bool isLoading;
  final VoidCallback onTap;

  const _ContactOptionTile({
    required this.option,
    required this.border,
    required this.isDark,
    required this.isLoading,
    required this.onTap,
  });

  // Icon and colors per type (same as the Help Center quick actions)
  _TileStyle _styleFor(BuildContext context, ContactOptionType type) {
    switch (type) {
      case ContactOptionType.email:
        return _TileStyle(
          icon: PhosphorIconsBold.envelopeSimple,
          iconFg: context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => isDark
              ? AppColors.blueDarkDarkMode
              : AppColors.blueDarkLightMode,
          ),
          iconBg: context.eventColorOr(
            (p) => p.bgPrimarySubtle,
            fwz: () => isDark
              ? AppColors.blueLightDarkMode
              : AppColors.blueLightLightMode,
          ),
        );
      case ContactOptionType.phone:
        return _TileStyle(
          icon: PhosphorIconsBold.deviceMobileCamera,
          iconFg: context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => isDark
              ? AppColors.greenDarkDarkMode
              : AppColors.greenDarkLightMode,
          ),
          iconBg: context.eventColorOr(
            (p) => p.bgPrimarySubtle,
            fwz: () => isDark
              ? AppColors.greenLightDarkMode
              : AppColors.greenLightLightMode,
          ),
        );
      case ContactOptionType.discord:
        return _TileStyle(
          icon: PhosphorIconsBold.discordLogo,
          iconFg: context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => isDark ? AppColors.discordLogo : AppColors.discordLogo,
          ),
          iconBg: context.eventColorOr(
            (p) => p.bgPrimarySubtle,
            fwz: () => isDark
              ? AppColors.discordBGDark.withValues(alpha: 0.1)
              : AppColors.discordBGLight,
          ),
        );
      case ContactOptionType.whatsapp:
        return _TileStyle(
          icon: PhosphorIconsBold.chatDots,
          iconFg: context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => isDark
              ? AppColors.pinkDarkDarkMode
              : AppColors.pinkDarkLightMode,
          ),
          iconBg: context.eventColorOr(
            (p) => p.bgPrimarySubtle,
            fwz: () => isDark
              ? AppColors.pinkLightDarkMode
              : AppColors.pinkLightLightMode,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _styleFor(context, option.type);

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: context.eventColorOr((p) => p.bgSurface, fwz: () => theme.colorScheme.secondaryContainer),
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 14),
          border: Border.all(color: border.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          children: [
            // Icon square (spinner while loading)
            Container(
              width: 52.r,
              height: 52.r,
              decoration: BoxDecoration(
                color: style.iconBg,
                borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 14),
              ),
              child: isLoading
                  ? Center(
                      child: SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: style.iconFg,
                        ),
                      ),
                    )
                  : Center(
                      child: PhosphorIcon(
                        style.icon,
                        size: 24.r,
                        color: style.iconFg,
                      ),
                    ),
            ),

            SizedBox(width: 16.w),

            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: context.eventText.or(EventTextKind.bodyLgMedium, fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    )),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    option.subtitle,
                    style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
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

class _TileStyle {
  final IconData icon;
  final Color iconFg;
  final Color iconBg;
  const _TileStyle({
    required this.icon,
    required this.iconFg,
    required this.iconBg,
  });
}
