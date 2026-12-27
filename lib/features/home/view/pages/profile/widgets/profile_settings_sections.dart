import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/app/providers/version_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/features/home/view/pages/profile/profile_view_model.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_dark_mode_tile.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_section_label.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_settings_tile.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// The Settings and General groups of the More tab, for members and
/// guests. Guests are asked to log in before Devices.
class ProfileSettingsSections extends StatelessWidget {
  final ProfileViewModel vm;
  final Color iconColor;
  final Color border;
  final bool signedIn;

  const ProfileSettingsSections({
    super.key,
    required this.vm,
    required this.iconColor,
    required this.border,
    required this.signedIn,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => Theme.of(context).colorScheme.primary);
    final badgeBg = primary.withValues(alpha: 0.1);
    final gap = SizedBox(height: 14.h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSectionLabel(label: l10n.moreSectionSettings),
        gap,
        ProfileSettingsGroup(
          border: border,
          children: [
            ProfileSettingsTile(
              icon: PhosphorIconsRegular.clockClockwise,
              label: l10n.profileAppUpdates,
              iconColor: iconColor,
              badge: vm.appVersion.isEmpty ? null : vm.appVersion,
              badgeBg: badgeBg,
              badgeFg: primary,
              onTap: VersionProvider.instance.openStore,
            ),
            ProfileSettingsTile(
              icon: PhosphorIconsRegular.globe,
              label: l10n.profileLanguage,
              iconColor: iconColor,
              badge: vm.currentLangLabel,
              badgeBg: badgeBg,
              badgeFg: primary,
              onTap: () => vm.toggleLanguage(context),
            ),
            ProfileDarkModeTile(vm: vm, iconColor: iconColor),
            ProfileSettingsTile(
              icon: PhosphorIconsRegular.devices,
              label: l10n.profileDevices,
              iconColor: iconColor,
              onTap: () {
                if (signedIn) {
                  context.push(AppRoutes.devices);
                } else {
                  AuthGate.guard(
                    context,
                    () => context.push(AppRoutes.devices),
                  );
                }
              },
            ),
          ],
        ),
        gap,
        ProfileSectionLabel(label: l10n.moreSectionGeneral),
        gap,
        ProfileSettingsGroup(
          border: border,
          children: [
            ProfileSettingsTile(
              icon: PhosphorIconsRegular.question,
              label: l10n.profileHelp,
              iconColor: iconColor,
              onTap: () => context.push(AppRoutes.helpCenter),
            ),
            ProfileSettingsTile(
              icon: PhosphorIconsRegular.shield,
              label: l10n.profilePrivacy,
              iconColor: iconColor,
              onTap: () => context.push(AppRoutes.privacyPolicy),
            ),
            ProfileSettingsTile(
              icon: PhosphorIconsRegular.note,
              label: l10n.profileTerms,
              iconColor: iconColor,
              onTap: () => context.push(AppRoutes.terms),
            ),
            ProfileSettingsTile(
              icon: PhosphorIconsRegular.phone,
              label: l10n.profileContactUs,
              iconColor: iconColor,
              onTap: () => context.push(AppRoutes.contactUs),
            ),
          ],
        ),
      ],
    );
  }
}
