import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/features/raffle_draw/view/raffle_draw_navigation.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_resolve_confirm_sheet.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_scan_error_sheet.dart';
import 'package:fwz/features/raffle_draw/view/widgets/raffle_draw_scan_result_sheet.dart';
import 'package:fwz/features/raffle_draw/view_model/raffle_draw_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Desk scan of a winner's ticket QR: the result sheet's pick opens the
/// note sheet that resolves it. Failures get warning or red sheets.
class RaffleDrawScanPage extends StatefulWidget {
  final String raffleId;
  final RaffleDrawViewModel viewModel;

  const RaffleDrawScanPage({
    super.key,
    required this.raffleId,
    required this.viewModel,
  });

  @override
  State<RaffleDrawScanPage> createState() => _RaffleDrawScanPageState();
}

class _RaffleDrawScanPageState extends State<RaffleDrawScanPage>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  String? _lastCode;
  bool _submitting = false;

  /// A result sheet is up: the camera keeps running behind it, and a
  /// second QR must not start another request or stack another sheet.
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_submitting || _sheetOpen) return;
    final code = capture.barcodes.isNotEmpty
        ? capture.barcodes.first.rawValue
        : null;
    if (code == null || code == _lastCode) return;

    _lastCode = code;
    setState(() => _submitting = true);

    RaffleDrawEntryModel? entry;
    AppError? failedError;

    try {
      entry = await widget.viewModel.scanVerify(code);
    } on DioException catch (e) {
      final inner = e.error;
      failedError = inner is AppError
          ? inner
          : AppError(code: AppErrorCode.unknown);
    } catch (_) {
      failedError = AppError(code: AppErrorCode.unknown);
    }

    if (!mounted) return;
    setState(() => _submitting = false);

    _sheetOpen = true;
    try {
      if (entry != null) {
        await _showResultSheet(entry);
      } else {
        await _showErrorSheet(failedError!);
      }
    } finally {
      _sheetOpen = false;
      _lastCode = null;
    }
  }

  /// Waits for the result sheet to close with a pick, then resolves (the
  /// sheets never stack).
  Future<void> _showResultSheet(RaffleDrawEntryModel entry) async {
    final status = await showRaffleDrawScanResultSheet(context, entry: entry);
    if (status == null || !mounted) return;
    await _resolveWithNote(entry, status);
  }

  /// Required-note sheet (as on the entry cards), then resolve; "No" or a
  /// failure ends the flow (scan again to retry).
  Future<void> _resolveWithNote(
    RaffleDrawEntryModel entry,
    String status,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (status) {
      'WON' => l10n.raffleDrawConfirmWinTitle,
      'LOST' => l10n.raffleDrawConfirmLoseTitle,
      _ => l10n.raffleDrawConfirmReportTitle,
    };
    final note = await showRaffleDrawResolveConfirmSheet(
      context,
      title: title,
      participantName: entry.user?.label ?? '',
    );
    if (note == null || !mounted) return;

    final outcome = await widget.viewModel.resolveEntry(
      entry.id,
      status: status,
      note: note,
    );
    if (outcome != RaffleDrawActionOutcome.success && mounted) {
      await showRaffleDrawResolveError(context, widget.viewModel);
    }
  }

  Future<void> _showErrorSheet(AppError error) {
    final l10n = AppLocalizations.of(context)!;
    switch (error.code) {
      case AppErrorCode.raffleNoOpenEntry:
        return showRaffleDrawScanErrorSheet(
          context,
          variant: RaffleDrawScanFeedbackVariant.warning,
          title: l10n.raffleDrawScanNoEntryTitle,
          subtitle: l10n.raffleDrawScanNoEntrySubtitle,
        );
      case AppErrorCode.raffleAlreadyWon:
        return showRaffleDrawScanErrorSheet(
          context,
          variant: RaffleDrawScanFeedbackVariant.warning,
          title: l10n.raffleDrawScanAlreadyWonTitle,
          subtitle: l10n.raffleDrawScanAlreadyWonSubtitle,
        );
      default:
        return showRaffleDrawScanErrorSheet(
          context,
          variant: RaffleDrawScanFeedbackVariant.invalid,
          title: l10n.raffleDrawScanInvalidTitle,
          subtitle: AppErrorMapper.map(error, context),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: AppSafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 35.r,
                      height: 35.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.outline,
                          width: 1.5,
                        ),
                      ),
                      child: PhosphorIcon(
                        PhosphorIconsBold.arrowLeft,
                        size: 20.r,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      l10n.raffleDrawScanTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.onPrimary,
                        fontSize: 28.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: Center(
                child: QrScannerViewfinder(
                  controller: _controller,
                  onDetect: _onDetect,
                  hint: l10n.raffleDrawScanHint,
                  isProcessing: _submitting,
                ),
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}
