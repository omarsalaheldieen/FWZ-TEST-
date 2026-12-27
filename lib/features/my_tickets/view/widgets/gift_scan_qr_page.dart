import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/scanner/qr_scanner_viewfinder.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Gift flow scanner for the recipient's personal QR. Pops the scanned code,
/// [kSwitchToUsername] to use a username instead, or null on cancel.
class GiftScanQrPage extends StatefulWidget {
  const GiftScanQrPage({super.key});

  /// Sentinel returned when the user opts to switch to the username flow
  /// instead of scanning — distinct from a real QR value or a plain cancel.
  static const String kSwitchToUsername = '\u0000__switch_to_username__';

  static Future<String?> show(BuildContext context) {
    return Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const GiftScanQrPage()));
  }

  @override
  State<GiftScanQrPage> createState() => _GiftScanQrPageState();
}

class _GiftScanQrPageState extends State<GiftScanQrPage>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  bool _handled = false;
  bool _isProcessing = false;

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

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled) return;
    final code = capture.barcodes.isNotEmpty
        ? capture.barcodes.first.rawValue
        : null;
    if (code == null || code.isEmpty) return;
    _handled = true;

    // Brief processing state so the scan visibly registers before popping.
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.of(context).pop(code);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // Full-screen camera: the event's always-dark page colour
      backgroundColor: context.eventMediaColors.bgCanvas,
      // The bottom button is pinned, so it gets the real device inset.
      body: AppSafeArea(
        pinnedButton: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      PhosphorIconsBold.arrowLeft,
                      color: MediaColors.text,
                      size: 22.r,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      l10n.giftScanTitle,
                      textAlign: TextAlign.center,
                      style: context.eventText
                          .or(
                            EventTextKind.titleLg,
                            fwz: TextStyle(
                              color: MediaColors.text,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          )
                          .copyWith(
                            color: context.eventColorOr(
                              (p) => context.eventMediaColors.textPrimary,
                              fwz: () => MediaColors.text,
                            ),
                          ),
                    ),
                  ),
                  // Flash toggle, filled with the accent when on
                  ValueListenableBuilder<MobileScannerState>(
                    valueListenable: _controller,
                    builder: (_, state, _) {
                      final isOn = state.torchState == TorchState.on;
                      return GestureDetector(
                        onTap: () => _controller.toggleTorch(),
                        child: Container(
                          width: 32.r,
                          height: 32.r,
                          decoration: BoxDecoration(
                            borderRadius: context.eventRadii.or(
                              EventRadiusToken.full,
                              fwz: 999,
                            ),
                            color: isOn
                                ? context.eventColorOr(
                                    (p) => p.actionPrimaryBg,
                                    fwz: () => context.appColors.accent,
                                  )
                                : Colors.transparent,
                            border: Border.all(
                              color: isOn
                                  ? Colors.transparent
                                  : MediaColors.text,
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            isOn
                                ? PhosphorIconsBold.flashlight
                                : PhosphorIconsRegular.flashlight,
                            color: isOn
                                ? context.eventColorOr(
                                    (p) => p.textOnPrimary,
                                    fwz: () => context.appColors.onAccent,
                                  )
                                : MediaColors.text,
                            size: 16.r,
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32.r,
                      height: 32.r,
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.full,
                          fwz: 999,
                        ),
                        border: Border.all(color: MediaColors.text, width: 1),
                      ),
                      child: Icon(
                        PhosphorIconsBold.x,
                        color: MediaColors.text,
                        size: 18.r,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: QrScannerViewfinder(
                    controller: _controller,
                    onDetect: _onDetect,
                    hint: l10n.giftScanInstruction,
                    isProcessing: _isProcessing,
                    // This page has its own looking/found line below
                    showStatus: false,
                  ),
                ),
              ),
              Text(
                _isProcessing ? l10n.giftScanFound : l10n.giftScanLooking,
                textAlign: TextAlign.center,
                style: context.eventText
                    .or(
                      EventTextKind.labelLg,
                      fwz: TextStyle(
                        color: Colors.white54,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    )
                    .copyWith(
                      color: context.eventColorOr(
                        (p) => MediaColors.text70,
                        fwz: () => Colors.white54,
                      ),
                    ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: OutlinedButton(
                  onPressed: _isProcessing
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pop(GiftScanQrPage.kSwitchToUsername),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: context.eventColorOr(
                        (p) => p.actionPrimaryBg,
                        fwz: () => context.appColors.accent,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: context.eventRadii.or(
                        EventRadiusToken.md,
                        fwz: 12,
                      ),
                    ),
                  ),
                  child: Text(
                    l10n.giftScanSwitchToUsername,
                    style: context.eventText
                        .or(
                          EventTextKind.bodySm,
                          fwz: TextStyle(
                            color: MediaColors.text,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                        .copyWith(
                          color: context.eventColorOr(
                            (p) => context.eventMediaColors.textSecondary,
                            fwz: () => MediaColors.text,
                          ),
                        ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}
