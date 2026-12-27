import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen server-down overlay on the root navigator (back is blocked),
/// in NoInternetPage's pink style with a retry button.
class ServerDownPage extends StatefulWidget {
  /// HTTP status code that triggered the overlay (500 / 502 / 503).
  final int statusCode;

  /// "Try Again": true on success (the overlay then pops), false to stay.
  final Future<bool> Function() onRetry;

  const ServerDownPage({
    super.key,
    required this.statusCode,
    required this.onRetry,
  });

  @override
  State<ServerDownPage> createState() => _ServerDownPageState();
}

class _ServerDownPageState extends State<ServerDownPage> {
  bool _isRetrying = false;

  Future<void> _handleRetry() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);

    final success = await widget.onRetry();

    // Still down: reset so the user can retry
    if (mounted && !success) {
      setState(() => _isRetrying = false);
    }
    // On success the view model pops this overlay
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
                    // Server-down icon
                    SvgPicture.asset(
                      'assets/images/Icons/server_down.svg',
                      width: 120.r,
                      height: 120.r,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),

                    SizedBox(height: 30.h),

                    // Title
                    Text(
                      l10n.serverDownTitle,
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
                      l10n.serverDownSubtitle,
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
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                l10n.serverDownRetry,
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
