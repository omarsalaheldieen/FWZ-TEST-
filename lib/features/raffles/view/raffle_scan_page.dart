import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/common/sheets/action_error_sheet.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/features/raffles/view/widgets/raffle_applied_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Attendee raffle scan (POST /raffles/scan). DetectionSpeed.normal keeps
/// retries possible; the camera stops in the background.
class RaffleScanPage extends StatefulWidget {
  const RaffleScanPage({super.key});

  @override
  State<RaffleScanPage> createState() => _RaffleScanPageState();
}

class _RaffleScanPageState extends State<RaffleScanPage>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;

  /// Last value handed to the server. Cleared after the result is
  /// dismissed so the same QR can be retried.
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
    unawaited(AnalyticsService.logRaffleScanOpened());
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

    RaffleModel? entered;
    String? errorMessage;
    String? errorCode;

    try {
      // The provider splices in the entered raffle (no refetch needed)
      entered = await RafflesProvider.instance.scan(code);
    } on DioException catch (e) {
      if (!mounted) return;
      final inner = e.error;
      errorCode = inner is AppError ? inner.code : AppErrorCode.unknown;
      errorMessage = inner is AppError
          ? AppErrorMapper.map(inner, context)
          : AppErrorMapper.map(AppError(code: AppErrorCode.unknown), context);
    } catch (_) {
      if (!mounted) return;
      errorCode = AppErrorCode.unknown;
      errorMessage = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
    }

    if (!mounted) return;
    setState(() => _submitting = false);

    if (entered != null) {
      // Pop the scanner first, then show the shared "You're In!" sheet
      context.pop();
      if (!mounted) return;
      // A repeat apply today gets its own sheet (as in raffle_card)
      if (entered.wasAlreadyAppliedToday) {
        await showRaffleAlreadyAppliedSheet(context);
      } else {
        await showRaffleAppliedSheet(context, raffle: entered);
      }
      return;
    }

    // Failure: error sheet; clearing _lastCode allows a retry
    unawaited(
      AnalyticsService.logRaffleScanFailed(reason: errorCode ?? 'unknown'),
    );
    if (!mounted) return;
    _sheetOpen = true;
    await showActionErrorSheet(
      context,
      icon: PhosphorIconsBold.xCircle,
      title: AppLocalizations.of(context)!.scanResultFailureTitle,
      subtitle: errorMessage!,
    );
    _sheetOpen = false;
    _lastCode = null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.eventColors.bgCanvas,
      body: AppSafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 35.r,
                      height: 35.r,
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.full,
                        border: Border.all(
                          color: context.eventColors.borderDefault,
                          width: 1.5,
                        ),
                      ),
                      child: PhosphorIcon(
                        PhosphorIconsBold.arrowLeft,
                        size: 20.r,
                        color: context.eventColors.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      l10n.raffleScanTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.eventText
                          .style(EventTextKind.displayMd)
                          .copyWith(color: context.eventColors.textPrimary),
                    ),
                  ),
                  // Torch toggle
                  ValueListenableBuilder<MobileScannerState>(
                    valueListenable: _controller,
                    builder: (_, state, _) {
                      final isOn = state.torchState == TorchState.on;
                      return GestureDetector(
                        onTap: () => unawaited(_controller.toggleTorch()),
                        child: Container(
                          width: 35.r,
                          height: 35.r,
                          decoration: BoxDecoration(
                            borderRadius: context.eventRadii.full,
                            border: Border.all(
                              color: context.eventColors.borderDefault,
                              width: 1.5,
                            ),
                          ),
                          child: PhosphorIcon(
                            isOn
                                ? PhosphorIconsFill.lightning
                                : PhosphorIconsBold.lightning,
                            size: 18.r,
                            color: isOn
                                ? context.eventColors.textAccent
                                : context.eventColors.textSecondary,
                          ),
                        ),
                      );
                    },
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
                  hint: l10n.raffleScanHint,
                  isProcessing: _submitting,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
              child: Text(
                l10n.raffleScanSubtitle,
                textAlign: TextAlign.center,
                style: context.eventText
                    .style(EventTextKind.bodySmLoose)
                    .copyWith(color: context.eventColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
