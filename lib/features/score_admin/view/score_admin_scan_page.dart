import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/common/sheets/action_error_sheet.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/permission_keys.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/features/score_admin/view/widgets/score_admin_no_event_view.dart';
import 'package:fwz/features/score_admin/view/widgets/score_result_sheet.dart';
import 'package:fwz/features/score_admin/view_model/score_admin_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff score scanner (permission re-checked here): POST /scores/scan with
/// the QR code and the staff event, then the result or error sheet.
class ScoreAdminScanPage extends StatelessWidget {
  const ScoreAdminScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final canAdjust = user?.hasPermission(PermissionKeys.scoreAdjust) ?? false;

    if (!canAdjust) {
      return const _NotAuthorizedView();
    }

    final eventId = context.watch<StaffEventProvider>().eventId;
    if (eventId == null) {
      return const ScoreAdminNoEventView();
    }

    return ChangeNotifierProvider<ScoreAdminViewModel>(
      key: ValueKey(eventId),
      create: (_) => ScoreAdminViewModel(eventId: eventId)..logScanOpened(),
      child: const _ScoreAdminScanView(),
    );
  }
}

class _ScoreAdminScanView extends StatefulWidget {
  const _ScoreAdminScanView();

  @override
  State<_ScoreAdminScanView> createState() => _ScoreAdminScanViewState();
}

class _ScoreAdminScanViewState extends State<_ScoreAdminScanView>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  String? _lastCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      // normal, not noDuplicates, so the same attendee can be rescanned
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

  Future<void> _onDetect(BarcodeCapture capture, ScoreAdminViewModel vm) async {
    if (vm.isScanning || vm.isShowingResult) return;
    final barcodes = capture.barcodes;
    final code = barcodes.isNotEmpty ? barcodes.first.rawValue : null;
    if (code == null || code == _lastCode) return;
    _lastCode = code;

    await vm.submitScan(qrCode: code);
    if (!mounted) return;
    await _handleScanResult(vm);
  }

  Future<void> _handleScanResult(ScoreAdminViewModel vm) async {
    final l10n = AppLocalizations.of(context)!;

    if (vm.scanError != null) {
      final message = AppErrorMapper.map(vm.scanError!, context);
      // "Scan Failed" title with the specific mapped message below
      await showActionErrorSheet(
        context,
        accentColor: context.appColors.danger,
        icon: PhosphorIconsBold.warningCircle,
        title: l10n.scanResultFailureTitle,
        subtitle: message,
      );
      vm.resetForNextScan();
      _lastCode = null;
      return;
    }

    if (vm.result == null) return;

    await showScoreResultSheet(context, vm: vm);
    if (!mounted) return;
    vm.resetForNextScan();
    _lastCode = null;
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
    final vm = context.watch<ScoreAdminViewModel>();
    final iconColor = theme.colorScheme.onSecondaryContainer;
    final borderColor = theme.colorScheme.outline;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  _HeaderIconButton(
                    icon: PhosphorIconsBold.arrowLeft,
                    iconColor: iconColor,
                    borderColor: borderColor,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.scoreAdminScanTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),

            // Live status pill, identical to the other scan screens'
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
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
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

            Expanded(
              child: Center(
                child: QrScannerViewfinder(
                  controller: _controller,
                  onDetect: (capture) => _onDetect(capture, vm),
                  hint: l10n.scoreAdminScanHint,
                  isProcessing: vm.isScanning,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Normal bordered icon button for the header — same as every other
/// staff scan screen's own _HeaderIconButton.
class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor),
        ),
        child: Icon(icon, color: iconColor, size: 19.r),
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
                color: context.appColors.danger,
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
