import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/privacy_policy/view_model/privacy_policy_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Privacy Policy: logo, title, last-updated date and a scrollable card of
/// sections (same layout as TermsPage).
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (_) => PrivacyPolicyViewModel(),
      child: const _PrivacyPolicyView(),
    );
  }
}

class _PrivacyPolicyView extends StatelessWidget {
  const _PrivacyPolicyView();

  @override
  Widget build(BuildContext context) {
    final vm = context.read<PrivacyPolicyViewModel>();
    final ui = vm.getUiModel(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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

              SizedBox(height: 25.h),

              // Logo
              SvgPicture.asset(
                'assets/images/fwz_logo.svg',
                width: 48.r,
                height: 48.r,
                colorFilter: ColorFilter.mode(
                  context.eventColorOr(
                    (p) => p.logoBrand,
                    fwz: () => isDark
                        ? theme.colorScheme.primary
                        : const Color(0xFFFF0074),
                  ),
                  BlendMode.srcIn,
                ),
              ),

              SizedBox(height: 20.h),

              // Page title
              Text(
                ui.pageTitle,
                textAlign: TextAlign.center,
                style: context.eventText.or(EventTextKind.titleMd, fwz: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 18.sp,
                )),
              ),

              SizedBox(height: 8.h),

              Text(
                '${ui.lastUpdated}: ${ui.lastUpdatedDate}',
                textAlign: TextAlign.center,
                style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                  color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer),
                ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer)),
              ),

              SizedBox(height: 25.h),

              // Policy sections
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(12.w, 20.h, 12.w, 20.h),
                    decoration: BoxDecoration(
                      color: context.eventColorOr((p) => p.bgSurface, fwz: () => theme.colorScheme.secondaryContainer),
                      borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 20),
                      border: Border.all(
                        color: context.eventColorOr((p) => p.borderDefault, fwz: () => theme.colorScheme.outline).withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: ui.sections
                          .map(
                            (section) => _buildSection(
                              context,
                              section.title,
                              section.body,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String body) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Text(
            title,
            style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.4,
            )),
          ),

          SizedBox(height: 12.h),

          Padding(
            padding: EdgeInsetsDirectional.only(start: 20.w),
            child: Text(
              body,
              style: context.eventText.or(EventTextKind.bodyLg, fwz: theme.textTheme.bodyLarge?.copyWith(
                height: 1.4,
                color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer),
              ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer)),
            ),
          ),
        ],
      ),
    );
  }
}
