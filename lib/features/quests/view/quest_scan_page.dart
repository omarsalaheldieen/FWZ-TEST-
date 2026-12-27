import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/quest/quest_model.dart';
import 'package:fwz/features/quests/view/widgets/quest_scan_result_sheet.dart';
import 'package:fwz/features/quests/view/widgets/quests_style.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Attendee quest scan (shared scanner setup, no permission gate). Posts
/// to /quests/:questId/scan with the scanned value as qrCode.
class QuestScanPage extends StatefulWidget {
  /// The quest's id, needed in the scan path (passed via GoRouter extra).
  final String questId;

  const QuestScanPage({super.key, required this.questId});

  @override
  State<QuestScanPage> createState() => _QuestScanPageState();
}

class _QuestScanPageState extends State<QuestScanPage>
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
    unawaited(AnalyticsService.logQuestScanOpened());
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

    QuestModel? scanned;
    String? errorMessage;
    String? errorCode;

    try {
      // The provider splices in the COMPLETED quest, so the list behind is
      // already current (no refetch).
      scanned = await QuestsProvider.instance.scan(widget.questId, code);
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

    if (scanned != null) {
      // A re-scan of a quest done earlier today isn't a new win
      if (scanned.wasAlreadyCompletedToday) {
        context.pop(true);
        if (!mounted) return;
        await showQuestScanAlreadyCompletedSheet(context);
        return;
      }
      final score = scanned.score;
      context.pop(true);
      if (!mounted) return;
      await showQuestScanSuccessSheet(context, score: score);
      return;
    }

    unawaited(
      AnalyticsService.logQuestScanFailed(reason: errorCode ?? 'unknown'),
    );
    if (!mounted) return;
    _sheetOpen = true;
    await showQuestScanErrorSheet(context, message: errorMessage!);
    _sheetOpen = false;
    _lastCode = null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: p.bgSurfaceSunken,
      body: AppSafeArea(
        child: Column(
          children: [
            // Top bar: back · centred title · torch
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Row(
                children: [
                  _CircleButton(
                    icon: rtl
                        ? PhosphorIconsBold.arrowRight
                        : PhosphorIconsBold.arrowLeft,
                    onTap: () => context.pop(),
                  ),
                  Expanded(
                    child: Text(
                      l10n.questScanTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: questsHeadline(context, size: 22),
                    ),
                  ),
                  ValueListenableBuilder<MobileScannerState>(
                    valueListenable: _controller,
                    builder: (_, state, _) {
                      final isOn = state.torchState == TorchState.on;
                      return _CircleButton(
                        icon: isOn
                            ? PhosphorIconsFill.lightning
                            : PhosphorIconsBold.lightning,
                        highlighted: isOn,
                        onTap: () => unawaited(_controller.toggleTorch()),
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
                  hint: l10n.questScanHint,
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

/// 34-px outlined circle (back / torch); orange fill while [highlighted].
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.r,
        height: 34.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.full,
          color: highlighted ? p.actionPrimaryBg : null,
          border: Border.all(
            color: highlighted ? p.actionPrimaryBg : p.borderStrong,
            width: 1.5,
          ),
        ),
        child: PhosphorIcon(
          icon,
          size: 18.r,
          color: highlighted ? p.textOnPrimary : p.textPrimary,
        ),
      ),
    );
  }
}
