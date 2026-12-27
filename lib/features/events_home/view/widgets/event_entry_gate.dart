import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/app_theme_scope.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Full-screen "Entering {event}" transition: at 300ms [onCovered] opens
/// the event page underneath; at 1050ms the gate fades out.
class EventEntryGate extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback onCovered;
  final VoidCallback onDone;

  const EventEntryGate({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onCovered,
    required this.onDone,
  });

  static OverlayEntry? _active;

  /// Opens [event]'s page behind the gate, with [then] pushed over it in
  /// the same step. [beforeOpen] runs once the gate covers the screen.
  static void enter(
    BuildContext context, {
    required EventModel event,
    String? then,
    VoidCallback? beforeOpen,
  }) {
    final router = GoRouter.of(context);
    // Load now so the page is ready when the gate lifts (Tickets reads it)
    unawaited(EventProvider.instance.select(event.routeKey));
    play(
      context,
      event: event,
      open: () {
        beforeOpen?.call();
        router.push(AppRoutes.event(event.routeKey));
        if (then != null) router.push(then);
      },
    );
  }

  /// Plays the gate and calls [open] once it covers the screen; just [open]
  /// when animations are off. A second tap while it runs is ignored.
  static void play(
    BuildContext context, {
    required EventModel event,
    required VoidCallback open,
  }) {
    if (_active != null) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      open();
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final tier = _heldTierFor(context, event);
    final subtitle = tier == null
        ? l10n.eventsHomeEnteringLoading
        : l10n.eventsHomeEnteringPass(tier);

    late final OverlayEntry entry;
    entry = OverlayEntry(
      // Wears the theme of the event being entered, so it lifts onto a
      // page of the same colours.
      builder: (_) => AppThemeScope(
        theme: AppThemeController.themeForEvent(event),
        child: EventEntryGate(
          title: event.title,
          subtitle: subtitle,
          onCovered: open,
          onDone: () {
            entry.remove();
            if (identical(_active, entry)) _active = null;
          },
        ),
      ),
    );
    _active = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  /// Tier of a ticket the user holds for [event]; known only when
  /// re-entering the last opened event.
  static String? _heldTierFor(BuildContext context, EventModel event) {
    if (!context.read<AppStateProvider>().isAuthenticated) return null;
    final dayIds = event.days.map((d) => d.id).toSet();
    if (dayIds.isEmpty) return null;
    for (final t in UserTicketsProvider.instance.tickets) {
      if (!t.isActiveTab || !dayIds.contains(t.ticket.eventDay.id)) continue;
      final tier = t.ticket.ticketType.title;
      if (tier.isNotEmpty) return tier;
    }
    return null;
  }

  @override
  State<EventEntryGate> createState() => _EventEntryGateState();
}

class _EventEntryGateState extends State<EventEntryGate>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 1400);

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  );

  late final Animation<double> _fadeIn = _interval(
    Duration.zero,
    FwzMotion.gateFade,
    Curves.ease,
  );
  late final Animation<double> _fadeOut = _interval(
    FwzMotion.gateReveal,
    FwzMotion.gateReveal + FwzMotion.gateFade,
    Curves.ease,
  );
  late final Animation<double> _title = _interval(
    FwzMotion.gateTitleDelay,
    FwzMotion.gateTitleDelay + FwzMotion.gateTitle,
    FwzMotion.gate,
  );
  late final Animation<double> _bar = _interval(
    FwzMotion.gateTitleDelay,
    FwzMotion.gateTitleDelay + FwzMotion.gateBar,
    Curves.ease,
  );

  bool _covered = false;

  Animation<double> _interval(Duration from, Duration to, Curve curve) {
    final total = _total.inMilliseconds;
    return CurvedAnimation(
      parent: _c,
      curve: Interval(
        from.inMilliseconds / total,
        (to.inMilliseconds / total).clamp(0.0, 1.0),
        curve: curve,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final coveredAt =
        FwzMotion.gateCovered.inMilliseconds / _total.inMilliseconds;
    _c.addListener(() {
      if (!_covered && _c.value >= coveredAt) {
        _covered = true;
        widget.onCovered();
      }
    });
    _c.forward().whenComplete(() {
      if (!_covered) {
        _covered = true;
        widget.onCovered();
      }
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = context.appColors;
    final accent = theme.colorScheme.primary;
    final background = colors.background;
    final label = colors.hint;
    final sub = colors.inkMuted;
    final body = theme.textTheme.bodySmall!;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final revealAt =
        FwzMotion.gateReveal.inMilliseconds / _total.inMilliseconds;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final opacity = (_fadeIn.value * (1 - _fadeOut.value)).clamp(0.0, 1.0);
        final t = _title.value;
        return IgnorePointer(
          // Taps reach the event page once the gate starts lifting.
          ignoring: _c.value >= revealAt,
          child: Opacity(
            opacity: opacity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // CSS: radial-gradient(420px 420px at 50% 45%, accent/.3 0%,
                // transparent 70%).
                final radius = 420.r / constraints.biggest.shortestSide;
                return DecoratedBox(
                  decoration: BoxDecoration(color: background),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.1),
                        radius: radius,
                        colors: [
                          accent.withValues(alpha: 0.3),
                          background.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.7],
                      ),
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.eventsHomeEntering,
                              style: body.copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w900,
                                letterSpacing: rtl ? 0 : 2.4,
                                color: label,
                              ),
                            ),
                            SizedBox(height: 14.h),
                            Transform.translate(
                              offset: Offset(0, 16.h * (1 - t)),
                              child: Transform.scale(
                                scale: 0.9 + 0.1 * t,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                  ),
                                  child: Text(
                                    widget.title.toUpperCase(),
                                    textAlign: TextAlign.center,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge
                                        ?.copyWith(
                                          height: 46 / 44,
                                          color: accent,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 14.h),
                            Text(
                              widget.subtitle,
                              textAlign: TextAlign.center,
                              style: body.copyWith(fontSize: 13.sp, color: sub),
                            ),
                            SizedBox(height: 20.h),
                            _ProgressBar(
                              value: _bar.value,
                              accent: accent,
                              track: isDark
                                  ? colors.surfaceRaised
                                  : colors.border,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// 120×3 track with a fill growing from the start edge.
class _ProgressBar extends StatelessWidget {
  final double value;
  final Color accent;
  final Color track;

  const _ProgressBar({
    required this.value,
    required this.accent,
    required this.track,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        width: 120.w,
        height: 3,
        child: ColoredBox(
          color: track,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: value,
              heightFactor: 1,
              child: ColoredBox(color: accent),
            ),
          ),
        ),
      ),
    );
  }
}
