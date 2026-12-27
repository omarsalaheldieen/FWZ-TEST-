import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/avatar_image.dart';
import 'package:fwz/common/sheets/avatar_photo_sheet.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/personal_info/delete_account_view_model.dart';
import 'package:fwz/features/settings/personal_info/personal_info_view_model.dart';
import 'package:fwz/features/settings/personal_info/view/delete_account_tile.dart';
import 'package:fwz/features/settings/personal_info/view/edit_birthday_page.dart';
import 'package:fwz/features/settings/personal_info/view/edit_country_city_page.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Personal info: avatar header, profile rows (tap to edit) and Delete
/// account.
class PersonalInfoPage extends StatelessWidget {
  const PersonalInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (ctx) =>
              PersonalInfoViewModel(userProvider: ctx.read<UserProvider>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              DeleteAccountViewModel(appState: ctx.read<AppStateProvider>()),
        ),
      ],
      child: const _PersonalInfoView(),
    );
  }
}

/// Top bar, avatar header and the info rows.
class _PersonalInfoView extends StatelessWidget {
  const _PersonalInfoView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PersonalInfoViewModel>();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final border = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () => theme.colorScheme.outline,
    );
    final iconColor = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText,
    );

    return Scaffold(
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      ),
      body: AppSafeArea(
        child: Column(
          children: [
            // Top bar
            _TopBar(title: l10n.personalInfoTitle),

            // Avatar header
            _AvatarHeader(vm: vm, isDark: isDark),

            // Info rows
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  children: [
                    // Username (read-only)
                    _InfoRow(
                      label: l10n.personalInfoUsername,
                      value: vm.username,
                      border: border,
                      iconColor: iconColor,
                      readOnly: true,
                    ),
                    // Nickname / displayName
                    _InfoRow(
                      label: l10n.personalInfoNickname,
                      value: vm.displayNameLabel,
                      border: border,
                      iconColor: iconColor,
                      onTap: () => context.push(
                        AppRoutes.editPersonalField,
                        extra: _EditFieldArgs(
                          title: l10n.personalInfoNickname,
                          fieldLabel: l10n.personalInfoNickname,
                          initialValue: vm.displayName,
                          onSave: vm.updateDisplayName,
                        ),
                      ),
                    ),
                    // Email (read-only)
                    _InfoRow(
                      label: l10n.personalInfoEmail,
                      value: vm.email,
                      border: border,
                      iconColor: iconColor,
                      readOnly: true,
                    ),
                    // Phone (read-only)
                    _InfoRow(
                      label: l10n.personalInfoPhone,
                      value: vm.phoneLabel,
                      border: border,
                      readOnly: true,
                      iconColor: iconColor,
                    ),
                    // First name
                    _InfoRow(
                      label: l10n.personalInfoFirstName,
                      value: vm.firstNameLabel,
                      border: border,
                      iconColor: iconColor,
                      onTap: () => context.push(
                        AppRoutes.editPersonalField,
                        extra: _EditFieldArgs(
                          title: l10n.personalInfoFirstName,
                          fieldLabel: l10n.personalInfoFirstName,
                          initialValue: vm.firstName,
                          onSave: vm.updateFirstName,
                          isRequired: false,
                        ),
                      ),
                    ),
                    // Last name
                    _InfoRow(
                      label: l10n.personalInfoLastName,
                      value: vm.lastNameLabel,
                      border: border,
                      iconColor: iconColor,
                      onTap: () => context.push(
                        AppRoutes.editPersonalField,
                        extra: _EditFieldArgs(
                          title: l10n.personalInfoLastName,
                          fieldLabel: l10n.personalInfoLastName,
                          initialValue: vm.lastName,
                          onSave: vm.updateLastName,
                          isRequired: false,
                        ),
                      ),
                    ),
                    // Gender
                    _InfoRow(
                      label: l10n.personalInfoGender,
                      value: vm.genderLabel,
                      border: border,
                      iconColor: iconColor,
                      onTap: () => context.push(
                        AppRoutes.editPersonalGender,
                        extra: _EditGenderArgs(
                          current: vm.gender,
                          onSave: vm.updateGender,
                        ),
                      ),
                    ),
                    // Date of Birth
                    _InfoRow(
                      label: l10n.personalInfoDateOfBirth,
                      value: vm.dateOfBirthLabel,
                      border: border,
                      iconColor: iconColor,
                      onTap: () => context.push(
                        AppRoutes.editPersonalBirthday,
                        extra: EditBirthdayArgs(
                          initialDate: vm.dateOfBirthAsDateTime,
                          onSave: vm.updateDateOfBirth,
                        ),
                      ),
                    ),
                    // Address
                    _InfoRow(
                      label: l10n.personalInfoAddress,
                      value: vm.addressLabel,
                      border: border,
                      iconColor: iconColor,
                      onTap: () => context.push(
                        AppRoutes.editPersonalField,
                        extra: _EditFieldArgs(
                          title: l10n.personalInfoAddress,
                          fieldLabel: l10n.personalInfoAddress,
                          initialValue: vm.address,
                          onSave: vm.updateAddress,
                          isRequired: false,
                        ),
                      ),
                    ),
                    // Country / city
                    _InfoRow(
                      label: l10n.personalInfoLocation,
                      value: '${vm.countryLabel} / ${vm.cityLabel}',
                      border: border,
                      iconColor: iconColor,
                      onTap: () => context.push(
                        AppRoutes.editPersonalCountryCity,
                        extra: EditCountryCityArgs(
                          initialCountry: vm.countryLabel == '———'
                              ? ''
                              : vm.countryLabel,
                          initialCity: vm.city,
                          onSave: vm.updateCountryAndCity,
                        ),
                      ),
                    ),

                    // Delete account
                    DeleteAccountTile(
                      iconColor: iconColor,
                      border: context.eventColorOr(
                        (p) => p.statusDangerBorder,
                        fwz: () => AppColors.error,
                      ),
                    ),

                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Back button and title.
class _TopBar extends StatelessWidget {
  final String title;
  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: Container(
              width: 35.r,
              height: 35.r,
              decoration: BoxDecoration(
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
                border: Border.all(
                  color: context.eventColorOr(
                    (p) => p.borderStrong,
                    fwz: () => Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkBorderColor
                        : AppColors.lightBorderColor,
                  ),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.arrowLeft,
                  size: 20.r,
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () =>
                        Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            title,
            style: context.eventText.or(
              EventTextKind.labelLg,
              fwz: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar with an edit badge (tap opens the photo sheet), upload spinner,
/// error, name and @username.
class _AvatarHeader extends StatelessWidget {
  final PersonalInfoViewModel vm;
  final bool isDark;

  const _AvatarHeader({required this.vm, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double ringSize = 120.r;
    final double avatarSize = 92.r;

    void openSheet() {
      AvatarPhotoSheet.show(
        context,
        onTakePhoto: () => vm.pickFromCamera(context),
        onChooseFromLibrary: () => vm.pickAndUploadAvatar(context),
        onRemovePhoto: vm.hasAvatar ? () => vm.removeAvatar() : null,
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
      child: Column(
        children: [
          GestureDetector(
            onTap: vm.isUploadingAvatar ? null : openSheet,
            child: SizedBox(
              width: ringSize,
              height: ringSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Avatar circle (AvatarImage, flicker-free)
                  AvatarImage(size: avatarSize, iconSize: 40.r),

                  // Upload overlay spinner
                  if (vm.isUploadingAvatar)
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: StaticColors.black.withValues(alpha: 0.45),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 28.r,
                          height: 28.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: StaticColors.white,
                          ),
                        ),
                      ),
                    ),

                  // Edit badge (hidden while uploading)
                  if (!vm.isUploadingAvatar)
                    Positioned(
                      bottom: 12.h,
                      right: 6.w,
                      child: Container(
                        width: 30.r,
                        height: 30.r,
                        decoration: BoxDecoration(
                          color: context.eventColorOr(
                            (p) => p.actionPrimaryBg,
                            fwz: () => theme.colorScheme.primary,
                          ),
                          borderRadius: context.eventRadii.or(
                            EventRadiusToken.full,
                            fwz: 999,
                          ),
                          border: Border.all(
                            color: context.eventColorOr(
                              (p) => p.bgCanvas,
                              fwz: () => theme.scaffoldBackgroundColor,
                            ),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: PhosphorIcon(
                            PhosphorIconsBold.pencilSimple,
                            size: 14.r,
                            color: context.eventColorOr(
                              (p) => p.textOnPrimary,
                              fwz: () => theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Upload error
          if (vm.avatarError != null) ...[
            SizedBox(height: 6.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                vm.avatarError!,
                style: context.eventText
                    .or(
                      EventTextKind.bodySm,
                      fwz: theme.textTheme.labelSmall?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.statusDangerFg,
                          fwz: () => theme.colorScheme.error,
                        ),
                      ),
                    )
                    ?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.statusDangerFg,
                        fwz: () => theme.colorScheme.error,
                      ),
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
          ],

          SizedBox(height: 10.h),
          Text(
            vm.displayName.isNotEmpty ? vm.displayName : vm.username,
            style: context.eventText.or(
              EventTextKind.titleLg,
              fwz: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 20.sp,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '@${vm.username}',
            style: context.eventText
                .or(
                  EventTextKind.bodyMd,
                  fwz: theme.textTheme.titleSmall?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => theme.colorScheme.onSecondaryContainer,
                    ),
                    fontWeight: FontWeight.w400,
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.textSecondary,
                    fwz: () => theme.colorScheme.onSecondaryContainer,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

/// Label and value, with an arrow unless read-only.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color border;
  final Color iconColor;
  final VoidCallback? onTap;
  final bool readOnly;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.border,
    required this.iconColor,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arrowColor = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => theme.colorScheme.onSecondaryContainer,
    );
    final isDashes = value == '———';

    return GestureDetector(
      onTap: readOnly ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: context.eventColorOr(
            (p) => p.bgSurface,
            fwz: () => theme.colorScheme.secondaryContainer,
          ),
          borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 14),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          children: [
            // Label (grey, fixed width)
            SizedBox(
              width: 96.w,
              child: Text(
                label,
                style: context.eventText
                    .or(
                      EventTextKind.bodyLg,
                      fwz: theme.textTheme.titleMedium?.copyWith(
                        color: iconColor,
                        fontWeight: FontWeight.w400,
                      ),
                    )
                    ?.copyWith(color: iconColor),
              ),
            ),
            SizedBox(width: 8.w),
            // Value
            Expanded(
              child: Text(
                value,
                style: context.eventText
                    .or(
                      EventTextKind.bodyLg,
                      fwz: theme.textTheme.titleMedium?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textPrimary,
                          fwz: () => theme.colorScheme.onPrimary,
                        ),
                        fontWeight: isDashes
                            ? FontWeight.w400
                            : FontWeight.w600,
                      ),
                    )
                    ?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textPrimary,
                        fwz: () => theme.colorScheme.onPrimary,
                      ),
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!readOnly) ...[
              SizedBox(width: 8.w),
              PhosphorIcon(
                PhosphorIconsBold.arrowRight,
                size: 20.r,
                color: arrowColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Route args for EditFieldPage (a GoRouter extra).
class EditFieldArgs {
  final String title; // Unused by EditFieldPage
  final String fieldLabel;
  final String initialValue;
  final Future<bool> Function(String) onSave;

  /// False: an empty save is allowed and clears the field (sends '').
  final bool isRequired;

  const EditFieldArgs({
    required this.title,
    required this.fieldLabel,
    required this.initialValue,
    required this.onSave,
    this.isRequired = true,
  });
}

// ignore: library_private_types_in_public_api
typedef _EditFieldArgs = EditFieldArgs;

/// Route args for EditGenderPage (a GoRouter extra).
class EditGenderArgs {
  final String current;
  final Future<bool> Function(String) onSave;

  const EditGenderArgs({required this.current, required this.onSave});
}

// ignore: library_private_types_in_public_api
typedef _EditGenderArgs = EditGenderArgs;
