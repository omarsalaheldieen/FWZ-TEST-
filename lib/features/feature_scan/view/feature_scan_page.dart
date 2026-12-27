import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/common/scanner/scan_gate.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/permission_keys.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/features/feature_scan/view/widgets/feature_scan_result_sheet.dart';
import 'package:fwz/features/feature_scan/view_model/feature_scan_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff ticket-feature scanner for the staff event: pick a SCAN feature
/// (shown even when there is only one), then scan. The server picks the
/// event day. Re-checks the permission itself.
class FeatureScanPage extends StatelessWidget {
  const FeatureScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final canScan =
        user?.hasPermission(PermissionKeys.featureScanProcess) ?? false;
    final eventId = context.watch<StaffEventProvider>().eventId;

    if (!canScan || eventId == null) {
      return const _NotAuthorizedView();
    }

    return ChangeNotifierProvider<FeatureScanViewModel>(
      // A new event id rebuilds the view model.
      key: ValueKey(eventId),
      create: (_) => FeatureScanViewModel(eventId: eventId)..logScanOpened(),
      child: const _FeatureScanView(),
    );
  }
}

class _FeatureScanView extends StatefulWidget {
  const _FeatureScanView();

  @override
  State<_FeatureScanView> createState() => _FeatureScanViewState();
}

class _FeatureScanViewState extends State<_FeatureScanView>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  final ScanGate _gate = ScanGate();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      // Not noDuplicates: the same QR may be rescanned for another feature/day.
      detectionSpeed: DetectionSpeed.normal,
      formats: const [BarcodeFormat.qrCode],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(_controller.start());
    } else {
      unawaited(_controller.stop());
    }
  }

  Future<void> _onDetect(
    BarcodeCapture capture,
    FeatureScanViewModel vm,
  ) async {
    if (vm.selectedFeatureId == null) return; // nothing selected yet
    final barcodes = capture.barcodes;
    final code = barcodes.isNotEmpty ? barcodes.first.rawValue?.trim() : null;
    if (code == null || code.isEmpty) return;
    // Every detection reaches the gate so it knows the code is in view.
    if (!_gate.tryStart(code)) return;

    try {
      await vm.submit(code);

      final feedback = vm.feedback;
      if (feedback == null || !mounted) return;

      await showFeatureScanResultSheet(context, feedback: feedback);
      if (!mounted) return;
      vm.resetForNextScan();
    } finally {
      _gate.finish();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<FeatureScanViewModel>();
    final iconColor = theme.colorScheme.onSecondaryContainer;
    final borderColor = theme.colorScheme.outline;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Close / flash
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  _HeaderIconButton(
                    icon: PhosphorIconsBold.x,
                    iconColor: iconColor,
                    borderColor: borderColor,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  ValueListenableBuilder<MobileScannerState>(
                    valueListenable: _controller,
                    builder: (_, state, _) {
                      final isOn = state.torchState == TorchState.on;
                      return _HeaderIconButton(
                        icon: isOn
                            ? PhosphorIconsBold.flashlight
                            : PhosphorIconsRegular.flashlight,
                        iconColor: iconColor,
                        borderColor: borderColor,
                        highlighted: isOn,
                        onTap: () => _controller.toggleTorch(),
                      );
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 4.h),
            Text(
              l10n.featureScanTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 16.sp,
              ),
            ),
            SizedBox(height: 10.h),

            // Live status pill (same as TicketScanPage)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7.r,
                    height: 7.r,
                    decoration: const BoxDecoration(
                      color: AppColors.lightSecondaryPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    l10n.ticketScanLiveStatus,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 11.sp,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),

            // Feature catalog: loading / error / empty / picker
            if (vm.isLoadingFeatures) ...[
              SizedBox(height: 14.h),
              const _FeatureLoadingRow(),
            ] else if (vm.hasLoadError) ...[
              SizedBox(height: 14.h),
              _InlineMessage(
                icon: PhosphorIconsBold.warningCircle,
                text: l10n.featureScanLoadError,
                color: theme.colorScheme.error,
              ),
            ] else if (vm.hasNoScannableFeatures) ...[
              SizedBox(height: 14.h),
              _InlineMessage(
                icon: PhosphorIconsBold.info,
                text: l10n.featureScanNoFeatures,
                color: iconColor,
              ),
            ] else if (vm.features.isNotEmpty) ...[
              // Shown even for one feature, so staff see what they scan against
              SizedBox(height: 14.h),
              SizedBox(
                height: 36.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: vm.features.length,
                  separatorBuilder: (_, _) => SizedBox(width: 8.w),
                  itemBuilder: (_, index) {
                    final feature = vm.features[index];
                    final isSelected = feature.id == vm.selectedFeatureId;
                    return _FeatureChip(
                      label: feature.name,
                      isSelected: isSelected,
                      borderColor: borderColor,
                      onTap: () {
                        // Same ticket may be scanned for another feature.
                        if (vm.selectedFeatureId != feature.id) {
                          _gate.forgetLastCode();
                        }
                        vm.setFeature(feature.id);
                      },
                    );
                  },
                ),
              ),
            ],

            // Camera, only once a feature is selected
            Expanded(
              child: Center(
                child: vm.selectedFeatureId == null
                    ? const SizedBox.shrink()
                    : QrScannerViewfinder(
                        controller: _controller,
                        onDetect: (capture) => _onDetect(capture, vm),
                        hint: l10n.featureScanHint,
                        isProcessing: vm.isSubmitting,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer row while the feature catalog loads (same footprint as chips).
class _FeatureLoadingRow extends StatelessWidget {
  const _FeatureLoadingRow();

  @override
  Widget build(BuildContext context) {
    final base = context.appColors.shimmerBase;
    return SizedBox(
      height: 36.h,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Container(
              width: 100.w,
              height: 36.h,
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InlineMessage({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Row(
        children: [
          Icon(icon, size: 18.r, color: color),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Normal bordered icon button for the header — same as TicketScanPage's.
class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final VoidCallback onTap;
  final bool highlighted;

  const _HeaderIconButton({
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          color: highlighted
              ? AppColors.lightSecondaryPrimary
              : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: highlighted ? Colors.transparent : borderColor,
          ),
        ),
        child: Icon(
          icon,
          color: highlighted ? AppColors.lightText : iconColor,
          size: 19.r,
        ),
      ),
    );
  }
}

/// Feature selector chip, same shape as TicketScanPage's _DayChip.
class _FeatureChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color borderColor;
  final VoidCallback onTap;

  const _FeatureChip({
    required this.label,
    required this.isSelected,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? Colors.transparent : borderColor,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isSelected
                ? theme.brightness == Brightness.dark
                      ? AppColors.lightText
                      : AppColors.darkText
                : theme.textTheme.bodySmall?.color,
            fontWeight: FontWeight.w700,
            fontSize: 13.sp,
          ),
        ),
      ),
    );
  }
}

/// Defensive fallback — shown only if this page is ever reached without
/// the required permission (the router guard should prevent this).
class _NotAuthorizedView extends StatelessWidget {
  const _NotAuthorizedView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                PhosphorIconsBold.lockKey,
                size: 48.r,
                color: AppColors.error,
              ),
              SizedBox(height: 16.h),
              Text(
                l10n.errorNotAuthorized,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 24.h),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
