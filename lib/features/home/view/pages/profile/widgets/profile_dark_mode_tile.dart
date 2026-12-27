import 'package:fwz/common/inputs/custom_toggle_switch.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/view/pages/profile/profile_view_model.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_settings_tile.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Dark-mode row with a switch; tapping the row toggles too. When the
/// event's theme has one mode, the switch shows that mode, greyed, and
/// taps do nothing.
class ProfileDarkModeTile extends StatelessWidget {
  final ProfileViewModel vm;
  final Color iconColor;

  const ProfileDarkModeTile({
    super.key,
    required this.vm,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fixed = context.eventTheme.fixedBrightness;
    void toggle() {
      if (fixed != null) return;
      context.read<ProfileViewModel>().toggleTheme();
    }

    return ProfileSettingsTile(
      icon: PhosphorIconsRegular.moon,
      label: l10n.profileDarkMode,
      iconColor: iconColor,
      onTap: toggle,
      trailing: Opacity(
        opacity: fixed == null ? 1 : 0.4,
        child: CustomToggleSwitch(
          value: fixed == null ? vm.isDarkMode : fixed == Brightness.dark,
          width: 55,
          height: 28,
          thumbSize: 22,
          onChanged: (_) => toggle(),
        ),
      ),
    );
  }
}
