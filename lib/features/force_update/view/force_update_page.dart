import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/app/providers/version_provider.dart';
import 'package:fwz/features/force_update/view_model/force_update_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Blocking "you must update" page (router gate); "Update Now" is the only
/// way out.
class ForceUpdatePage extends StatefulWidget {
  const ForceUpdatePage({super.key});

  @override
  State<ForceUpdatePage> createState() => _ForceUpdatePageState();
}

class _ForceUpdatePageState extends State<ForceUpdatePage> {
  late final ForceUpdateViewModel _vm;
  bool _isLaunching = false;

  @override
  void initState() {
    super.initState();
    _vm = ForceUpdateViewModel(
      versionProvider: context.read<VersionProvider>(),
    );
  }

  Future<void> _handleUpdate() async {
    if (_isLaunching) return;
    setState(() => _isLaunching = true);
    try {
      await _vm.openStore();
    } finally {
      if (mounted) setState(() => _isLaunching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final primary = theme.colorScheme.primary;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96.r,
                  height: 96.r,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    PhosphorIconsBold.deviceMobileCamera,
                    size: 52.r,
                    color: primary,
                  ),
                ),
                SizedBox(height: 28.h),
                Text(
                  l10n.forceUpdateTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 24.sp,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  l10n.forceUpdateMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w400,
                    height: 1.6,
                  ),
                ),
                SizedBox(height: 32.h),
                CustomButton(
                  text: l10n.forceUpdateButton,
                  isLoading: _isLaunching,
                  onPressed: _handleUpdate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
