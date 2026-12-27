import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// App-wide "server is busy" notice with a live countdown, shown while
/// [ServerOverload] holds requests. The ticker runs only while visible.
class ServerBusyBanner extends StatefulWidget {
  const ServerBusyBanner({super.key});

  @override
  State<ServerBusyBanner> createState() => _ServerBusyBannerState();
}

class _ServerBusyBannerState extends State<ServerBusyBanner> {
  static const _motion = Duration(milliseconds: 250);

  final ServerOverload _guard = ServerOverload.instance;
  Timer? _ticker;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _guard.addListener(_onGuardChanged);
    _onGuardChanged();
  }

  @override
  void dispose() {
    _guard.removeListener(_onGuardChanged);
    _ticker?.cancel();
    super.dispose();
  }

  void _onGuardChanged() {
    final blocked = _guard.isBlocked;
    if (blocked) {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
    if (blocked != _visible && mounted) setState(() => _visible = blocked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = context.eventColorOr(
      (p) => p.bgSurfaceRaised,
      fwz: () => isDark ? AppColors.darkText : AppColors.darkBg,
    );
    final tone = context.eventColorOr(
      (p) => p.statusWarningFg,
      fwz: () => AppColors.homePink,
    );
    final ink = context.eventColorOr((p) => p.textPrimary, fwz: () => isDark ? AppColors.lightText : AppColors.darkText);
    final seconds = _guard.remainingSeconds;

    return IgnorePointer(
      ignoring: !_visible,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: AnimatedSlide(
            offset: _visible ? Offset.zero : const Offset(0, -1.5),
            duration: _motion,
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _visible ? 1 : 0,
              duration: _motion,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                child: Semantics(
                  liveRegion: true,
                  child: Material(
                    color: background,
                    elevation: 6,
                    shadowColor: context.eventColorOr(
                      (p) => ShadowColors.popover,
                      fwz: () => StaticColors.black.withValues(alpha: 0.4),
                    ),
                    borderRadius: context.eventRadii.or(
                      EventRadiusToken.xl,
                      fwz: 12,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32.r,
                            height: 32.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: tone.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: PhosphorIcon(
                              PhosphorIconsFill.hourglassMedium,
                              size: 18.r,
                              color: tone,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.serverBusyTitle,
                                  style: context.eventText.or(EventTextKind.labelLg, fwz: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  )).copyWith(color: ink),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  seconds > 0
                                      ? l10n.serverBusyRetryIn(
                                          seconds.toString(),
                                        )
                                      : l10n.serverBusyRetryShortly,
                                  style: context.eventText.or(EventTextKind.bodySmLoose, fwz: TextStyle(
                                    fontSize: 13.sp,
                                    color: ink.withValues(alpha: 0.75),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  )).copyWith(color: ink.withValues(alpha: 0.75), fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ]),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
