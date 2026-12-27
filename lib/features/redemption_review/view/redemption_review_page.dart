import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/common/sheets/action_error_sheet.dart';
import 'package:fwz/common/sheets/confirm_action_sheet.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/permission_keys.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/features/redemption_review/view/widgets/redemption_confirm_sheet.dart';
import 'package:fwz/features/redemption_review/view/widgets/redemption_success_sheet.dart';
import 'package:fwz/features/redemption_review/view_model/redemption_review_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff prize-redemption scanner (permission re-checked here) for the
/// selected staff event (StaffEventProvider).
class RedemptionReviewPage extends StatelessWidget {
  const RedemptionReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final canReview =
        user?.hasPermission(PermissionKeys.redemptionProcess) ?? false;

    if (!canReview) {
      return const _NotAuthorizedView();
    }

    final eventId = context.watch<StaffEventProvider>().eventId;
    if (eventId == null) {
      return const _NoActiveEventView(isLoading: false);
    }

    return ChangeNotifierProvider<RedemptionReviewViewModel>(
      key: ValueKey(eventId),
      create: (_) =>
          RedemptionReviewViewModel(eventId: eventId)..logScanOpened(),
      child: const _RedemptionReviewView(),
    );
  }
}

class _RedemptionReviewView extends StatefulWidget {
  const _RedemptionReviewView();

  @override
  State<_RedemptionReviewView> createState() => _RedemptionReviewViewState();
}

class _RedemptionReviewViewState extends State<_RedemptionReviewView>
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

  Future<void> _onDetect(
    BarcodeCapture capture,
    RedemptionReviewViewModel vm,
  ) async {
    if (vm.isReviewing || vm.isShowingResult) return;
    final barcodes = capture.barcodes;
    final code = barcodes.isNotEmpty ? barcodes.first.rawValue : null;
    if (code == null || code == _lastCode) return;
    _lastCode = code;

    await vm.submitReview(code);
    if (!mounted) return;
    await _handleReviewResult(vm);
  }

  /// One confirm sheet for every review outcome; only a request failure
  /// gets a dialog. A confirmed redemption ends on the success sheet.
  Future<void> _handleReviewResult(RedemptionReviewViewModel vm) async {
    final l10n = AppLocalizations.of(context)!;

    if (vm.reviewError != null) {
      final message = AppErrorMapper.map(vm.reviewError!, context);
      await _showInfoDialog(
        icon: PhosphorIconsBold.warningCircle,
        color: AppColors.error,
        title: l10n.errorGeneral,
        message: message,
      );
      vm.resetForNextScan();
      _lastCode = null;
      return;
    }

    if (vm.review == null) return;

    final wantsToConfirm = await showRedemptionConfirmSheet(
      context,
      viewModel: vm,
    );
    if (!mounted) return;
    if (wantsToConfirm == true) {
      // The itemized sheet has closed; the Yes/No sheet is its own route
      final review = vm.review;
      if (review != null) {
        var didConfirm = false;
        // A real failure (not a plain "No") gets the failure sheet
        var confirmFailed = false;
        await showConfirmActionSheet(
          context,
          title: l10n.redemptionConfirmDialogTitle,
          message: l10n.redemptionConfirmDialogMessage(review.user.label),
          iconData: PhosphorIconsBold.gift,
          confirmLabel: l10n.operateRemoveConfirmYes,
          cancelLabel: l10n.operateRemoveConfirmNo,
          iconHasBackground: true,
          actionColor: AppColors.success,
          onConfirm: () async {
            try {
              final success = await vm.confirmReservation();
              if (!context.mounted) return;
              if (success) {
                didConfirm = true;
              } else {
                confirmFailed = true;
              }
            } catch (e, st) {
              // Other errors rethrow from the VM; show the failure sheet
              // (generic copy) instead of failing silently
              AppLogger().error(
                '[RedemptionReviewPage] confirm reservation failed',
                e,
                st,
              );
              confirmFailed = true;
            }
            // Either outcome closes this sheet; failures get their own
            if (context.mounted) Navigator.of(context).pop();
          },
        );
        if (didConfirm) {
          // Read before resetForNextScan() clears it (server line items)
          final result = vm.confirmResult;
          if (result != null) {
            await showRedemptionSuccessSheet(context, result: result);
          }
        } else if (confirmFailed) {
          if (!mounted) return;
          await _showConfirmFailureSheet(vm.confirmInvalidStatus);
        }
      }
    }
    vm.resetForNextScan();
    _lastCode = null;
  }

  /// Copy for a reservation that is no longer open, by the server's
  /// [status]; null or unknown gets the generic copy.
  Future<void> _showConfirmFailureSheet(String? status) async {
    final l10n = AppLocalizations.of(context)!;
    final String title;
    final String subtitle;
    switch ((status ?? '').toUpperCase()) {
      case 'CANCELLED':
      case 'CANCELED':
        title = l10n.redemptionConfirmErrorCancelledTitle;
        subtitle = l10n.redemptionConfirmErrorCancelledMessage;
        break;
      case 'FULFILLED':
      case 'COMPLETED':
        title = l10n.redemptionConfirmErrorFulfilledTitle;
        subtitle = l10n.redemptionConfirmErrorFulfilledMessage;
        break;
      case 'EXPIRED':
        title = l10n.redemptionConfirmErrorExpiredTitle;
        subtitle = l10n.redemptionConfirmErrorExpiredMessage;
        break;
      default:
        // Unknown or missing status: generic copy
        title = l10n.redemptionConfirmErrorGenericTitle;
        subtitle = l10n.redemptionConfirmErrorNoLongerOpen;
    }
    await showActionErrorSheet(
      context,
      accentColor: AppColors.error,
      icon: PhosphorIconsBold.warningCircle,
      title: title,
      subtitle: subtitle,
      buttonText: l10n.redemptionConfirmCloseButton,
    );
  }

  Future<void> _showInfoDialog({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(icon, color: color, size: 40.r),
        title: Text(title, textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.back),
            ),
          ),
        ],
      ),
    );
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
    final vm = context.watch<RedemptionReviewViewModel>();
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
                  l10n.redemptionReviewScanTitle,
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

            Expanded(
              child: Center(
                child: QrScannerViewfinder(
                  controller: _controller,
                  onDetect: (capture) => _onDetect(capture, vm),
                  hint: l10n.redemptionReviewHint,
                  isProcessing: vm.isReviewing,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Normal bordered icon button for the header — same as
/// TicketScanPage/FeatureScanPage's own _HeaderIconButton.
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

/// Loading while the active event resolves, or a "no active event" message.
class _NoActiveEventView extends StatelessWidget {
  final bool isLoading;

  const _NoActiveEventView({required this.isLoading});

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
              if (isLoading)
                const CircularProgressIndicator()
              else ...[
                Icon(
                  PhosphorIconsBold.calendarX,
                  size: 48.r,
                  color: AppColors.error,
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.redemptionReviewNoActiveEvent,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 24.h),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.back),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
