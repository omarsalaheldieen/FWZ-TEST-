import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Offline overlay pushed on the root navigator (back is blocked): a Lottie
/// body with switchable face animations and a retry button.
class NoInternetPage extends StatefulWidget {
  final VoidCallback onRetry;
  const NoInternetPage({super.key, required this.onRetry});

  @override
  State<NoInternetPage> createState() => _NoInternetPageState();
}

class _NoInternetPageState extends State<NoInternetPage> {
  static const _bodyAsset = 'assets/lottie/body.json';

  static const _lottieAssets = [
    'assets/lottie/OPEN_EYES.json',
    'assets/lottie/SMILING_EYES.json',
    'assets/lottie/WELCOME_TEXT.json',
  ];

  int _lottieIndex = 0;
  bool _isRetrying = false;

  void _switchLottie() {
    setState(() {
      _lottieIndex = (_lottieIndex + 1) % _lottieAssets.length;
    });
  }

  void _handleRetry() {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    widget.onRetry();
    // Reset after a short delay in case connectivity check is fast
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isRetrying = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFD9045B), Color(0xFFB8004C)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Lottie icon: the body behind, one switchable layer on top
                    SizedBox(
                      width: 280.w,
                      height: 280.w,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Base layer, always visible behind the rest
                          Lottie.asset(
                            _bodyAsset,
                            width: 280.w,
                            height: 280.h,
                            fit: BoxFit.contain,
                            repeat: true,
                          ),

                          // Switchable layers; only the active one shows
                          ...List.generate(_lottieAssets.length, (i) {
                            final isActive = i == _lottieIndex;
                            return AnimatedOpacity(
                              duration: const Duration(milliseconds: 0),
                              opacity: isActive ? 1 : 0,
                              child: IgnorePointer(
                                ignoring: !isActive,
                                child: Lottie.asset(
                                  _lottieAssets[i],
                                  width: 280.w,
                                  height: 280.h,
                                  fit: BoxFit.contain,
                                  repeat: true,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // Switch animation button
                    TextButton.icon(
                      onPressed: _switchLottie,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                      ),
                      icon: Icon(
                        PhosphorIconsBold.arrowsClockwise,
                        size: 16.r,
                        color: Colors.white,
                      ),
                      label: Text(
                        l10n.noInternetSwitchAnimation,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    SizedBox(height: 18.h),

                    // Title
                    Text(
                      l10n.noInternetTitle, // "Anyone Home"
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // Subtitle
                    Text(
                      l10n.noInternetSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14.sp,
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: 40.h),

                    // Retry button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _isRetrying ? null : _handleRetry,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                        ),
                        child: _isRetrying
                            ? SizedBox(
                                width: 20.r,
                                height: 20.r,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                l10n.noInternetRetry,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
