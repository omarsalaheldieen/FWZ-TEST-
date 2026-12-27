import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/common/scanner/scan_gate.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/permission_keys.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/features/ticket_scan/view/widgets/checkpoint_label_sheet.dart';
import 'package:fwz/features/ticket_scan/view/widgets/scan_result_sheet.dart';
import 'package:fwz/features/ticket_scan/view_model/ticket_scan_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff ticket check-in scanner for the selected event. Re-checks the
/// entry-scan permission; the camera shows only inside the viewfinder.
class TicketScanPage extends StatelessWidget {
  const TicketScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final canScan =
        user?.hasPermission(PermissionKeys.entryScanCreate) ?? false;
    final eventId = context.watch<StaffEventProvider>().eventId;

    if (!canScan || eventId == null) {
      return const _NotAuthorizedView();
    }

    return ChangeNotifierProvider<TicketScanViewModel>(
      // A new event id rebuilds the view model.
      key: ValueKey(eventId),
      create: (_) => TicketScanViewModel(eventId: eventId)..logScanOpened(),
      child: const _TicketScanView(),
    );
  }
}

class _TicketScanView extends StatefulWidget {
  const _TicketScanView();

  @override
  State<_TicketScanView> createState() => _TicketScanViewState();
}

class _TicketScanViewState extends State<_TicketScanView>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  final ScanGate _gate = ScanGate();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      // Not noDuplicates: a real rescan must still reach the server.
      detectionSpeed: DetectionSpeed.normal,
      formats: const [BarcodeFormat.qrCode],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Release the camera while in the background
    if (!_controller.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(_controller.start());
    } else {
      unawaited(_controller.stop());
    }
  }

  Future<void> _onDetect(BarcodeCapture capture, TicketScanViewModel vm) async {
    final barcodes = capture.barcodes;
    final code = barcodes.isNotEmpty ? barcodes.first.rawValue?.trim() : null;
    if (code == null || code.isEmpty) return;
    // Every detection reaches the gate so it knows the code is in view.
    if (!_gate.tryStart(code)) return;

    try {
      await vm.submit(code, context);

      final feedback = vm.feedback;
      if (feedback == null || !mounted) return;

      await showScanResultSheet(context, feedback: feedback);
      if (!mounted) return;
      vm.resetForNextScan();
    } finally {
      _gate.finish();
    }
  }

  Future<void> _editCheckpoint(TicketScanViewModel vm) async {
    final result = await showCheckpointLabelSheet(
      context,
      initialValue: vm.checkpointLabel,
    );
    if (result == null || !mounted) return;
    await vm.setCheckpointLabel(result);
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
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<TicketScanViewModel>();
    final eventTitle = context.watch<StaffEventProvider>().event?.title;
    final iconColor = colors.inkMuted;
    final borderColor = colors.border;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Close (left) and flash (right)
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
              l10n.ticketScanTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 16.sp,
              ),
            ),
            if (eventTitle != null && eventTitle.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Text(
                  eventTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ),
            ],
            SizedBox(height: 10.h),

            // Live status pill + checkpoint pill
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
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
                          color: colors.accent,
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
                _CheckpointPill(
                  label: vm.checkpointLabel,
                  onTap: () => _editCheckpoint(vm),
                ),
              ],
            ),

            // Camera, cropped to the viewfinder box
            Expanded(
              child: Center(
                child: QrScannerViewfinder(
                  controller: _controller,
                  onDetect: (capture) => _onDetect(capture, vm),
                  hint: l10n.ticketScanHint,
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

/// Checkpoint sent with every scan; tap to set or change it.
class _CheckpointPill extends StatelessWidget {
  final String? label;
  final VoidCallback onTap;

  const _CheckpointPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final isSet = label != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(maxWidth: 220.w),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: isSet ? colors.accent : colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              PhosphorIconsBold.mapPin,
              size: 13.r,
              color: isSet ? colors.accent : colors.hint,
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                label ?? l10n.ticketScanCheckpointNotSet,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 11.sp,
                  color: isSet ? colors.ink : colors.inkMuted,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              PhosphorIconsBold.pencilSimple,
              size: 11.r,
              color: colors.hint,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bordered circular header button (accent fill when highlighted).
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
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          color: highlighted ? colors.accent : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: highlighted ? Colors.transparent : borderColor,
          ),
        ),
        child: Icon(
          icon,
          color: highlighted ? colors.onAccent : iconColor,
          size: 19.r,
        ),
      ),
    );
  }
}

/// Shown if the page is reached without the permission or a selected event
/// (the router guard normally prevents both).
class _NotAuthorizedView extends StatelessWidget {
  const _NotAuthorizedView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(PhosphorIconsBold.lockKey, size: 48.r, color: colors.danger),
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
