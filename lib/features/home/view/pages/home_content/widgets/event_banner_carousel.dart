import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/banner/banner_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Card height in design units.
const double _kCardHeight = 340;

/// Horizontal gap around each page, in design units.
const double _kPageGap = 6;

/// How often the carousel auto-advances to the next page.
const Duration _kAutoPlayInterval = Duration(seconds: 200);

/// Banner card ink: a dark photo poster in both modes, coloured from the
/// event's always-dark palette.
const Color _kCardInk = MediaColors.text;

/// Event page carousel of `GET /banners?eventId=` hero posters: loops,
/// auto-advances, page dots when there is more than one.
class EventBannerCarousel extends StatefulWidget {
  /// The event's banners; a shimmer shows while this is empty.
  final List<BannerModel> apiBanners;

  final int currentIndex;
  final PageController controller;
  final ValueChanged<int> onPageChanged;

  /// Reports a banner tap; routing lives in HomeContentViewModel.onBannerTap.
  final void Function(BuildContext context, BannerModel banner) onBannerTap;

  final bool isLoading;

  const EventBannerCarousel({
    super.key,
    this.apiBanners = const [],
    required this.currentIndex,
    required this.controller,
    required this.onPageChanged,
    required this.onBannerTap,
    this.isLoading = false,
  });

  @override
  State<EventBannerCarousel> createState() => _EventBannerCarouselState();
}

class _EventBannerCarouselState extends State<EventBannerCarousel> {
  int get _pageCount => widget.apiBanners.length;

  /// Only more than one banner swipes, loops, auto-advances and shows dots.
  bool get _canLoop => _pageCount > 1;

  /// Laps in each direction; a bounded range because itemCount: null can't
  /// loop backward. Kept small: with viewportFraction < 1 the page width is
  /// fractional, and at millions of pixels the sliver's scroll extent drifts
  /// past Flutter's layout tolerance (assertion on every frame). The loop
  /// stays endless through [_recenterIfNearEdge].
  static const int _kLoopMultiplier = 20;

  /// Laps from either end of the range at which a settled page jumps back to
  /// the middle.
  static const int _kRecenterLaps = 2;

  /// Virtual page count: the real banners repeated in each direction.
  int get _virtualItemCount => _pageCount * _kLoopMultiplier * 2;

  /// Middle of the virtual range; maps to banner 0, so the first jump is
  /// invisible.
  int get _startPage => _pageCount * _kLoopMultiplier;

  /// Maps a raw PageView index to a banner index (safe for negatives). Only
  /// call when _pageCount > 0.
  int _realIndex(int rawIndex) =>
      ((rawIndex % _pageCount) + _pageCount) % _pageCount;

  /// Centering runs once; later banner changes don't jump the user back.
  bool _centeredOnce = false;

  /// Jumps to [_startPage] once banners exist (the controller is created with
  /// initialPage 0 before data arrives). Safe to call on every build.
  void _maybeCenterOnFirstLoad() {
    if (_centeredOnce) return;
    if (widget.isLoading || _pageCount <= 1) return;
    _centeredOnce = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.controller.hasClients) {
        widget.controller.jumpToPage(_startPage);
      }
    });
  }

  /// When a scroll settles near either end of the virtual range, jumps to the
  /// same banner in the middle (invisible: same card, same position).
  bool _recenterIfNearEdge(ScrollEndNotification notification) {
    if (notification.depth != 0 || !_canLoop) return false;
    final controller = widget.controller;
    if (!controller.hasClients) return false;
    final page = controller.page?.round();
    if (page == null) return false;
    final margin = _pageCount * _kRecenterLaps;
    if (page >= margin && page < _virtualItemCount - margin) return false;
    final target = _startPage + _realIndex(page);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !controller.hasClients) return;
      controller.jumpToPage(target);
    });
    return false;
  }

  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _autoPlayTimer = Timer.periodic(_kAutoPlayInterval, (_) => _autoAdvance());
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    super.dispose();
  }

  /// Advances one page per tick via nextPage() (the loop has no wraparound);
  /// skips the tick while loading, with one page, or when detached.
  void _autoAdvance() {
    if (!mounted) return;
    if (widget.isLoading) return;
    if (_pageCount <= 1) return;
    if (!widget.controller.hasClients) return;

    widget.controller.nextPage(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  /// Forwards page changes and restarts the auto-play timer, so a swipe isn't
  /// interrupted by the next tick.
  void _handlePageChanged(int index) {
    widget.onPageChanged(index);
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(_kAutoPlayInterval, (_) => _autoAdvance());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    // Shimmer while loading
    if (widget.isLoading || _pageCount == 0) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SizedBox(
          height: _kCardHeight.h,
          child: ShimmerBox(
            width: double.infinity,
            height: double.infinity,
            borderRadius: context.eventRadius.xxl,
          ),
        ),
      );
    }

    // Center the controller for looping before the PageView reads it.
    _maybeCenterOnFirstLoad();

    return Column(
      children: [
        SizedBox(
          height: _kCardHeight.h,
          child: NotificationListener<ScrollEndNotification>(
            onNotification: _recenterIfNearEdge,
            child: PageView.builder(
              controller: widget.controller,
              onPageChanged: _handlePageChanged,
              // One banner: nothing to swipe to.
              physics: _canLoop ? null : const NeverScrollableScrollPhysics(),
              // Bounded loop range (itemCount: null can't loop backward);
              // a single banner gets one page.
              itemCount: _canLoop ? _virtualItemCount : 1,
              // Clip.none so the card glow isn't cut off at the edges.
              clipBehavior: Clip.none,
              itemBuilder: (context, rawIndex) {
                final banner = widget.apiBanners[_realIndex(rawIndex)];
                return Padding(
                  key: ValueKey('carousel_page_$rawIndex'),
                  // Narrow gap; with viewportFraction < 1, neighbors peek.
                  padding: EdgeInsets.symmetric(horizontal: _kPageGap.w),
                  child: _CarouselCardShell(
                    child: _BannerCard(
                      banner: banner,
                      onTap: (b) => widget.onBannerTap(context, b),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // No dots for a single banner
        if (_canLoop) ...[
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pageCount, (i) {
              final isActive = i == _realIndex(widget.currentIndex);
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: EdgeInsets.symmetric(horizontal: 3.5.w),
                width: isActive ? 20.w : 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  borderRadius: isActive
                      ? context.eventRadii.full
                      : context.eventRadii.xxs,
                  color: isActive ? p.actionPrimaryBg : p.borderSubtle,
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

// Rounded clip with the blue outer glow; the shell itself isn't clipped so
// the shadow can bleed out.
class _CarouselCardShell extends StatelessWidget {
  final Widget child;

  const _CarouselCardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final radius = context.eventRadii.xxl;
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: context.eventMediaColors.secondaryGlow,
            blurRadius: 40,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: radius, child: child),
    );
  }
}

// Card background: network image (shimmer while loading), PNG fallback.
class _BannerImage extends StatelessWidget {
  final String imageUrl;

  const _BannerImage({required this.imageUrl});

  static const _localFallback = Image(
    image: AssetImage('assets/images/onboarding/3.png'),
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
  );

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) return _localFallback;

    // The real card size lets AppNetworkImage bound the decode to it.
    return LayoutBuilder(
      builder: (context, constraints) => AppNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: constraints.maxWidth,
        height: constraints.maxHeight,
        errorWidget: _localFallback,
      ),
    );
  }
}

// Text styles, line limits and spacing of the card copy.
abstract final class _Copy {
  static const headlineMaxLines = 4;
  static const bodyMaxLines = 3;

  /// Body lines when the countdown and the CTA both show.
  static const bodyMaxLinesCompact = 2;

  static TextStyle tag(BuildContext context) => context.eventText
      .style(EventTextKind.badge)
      .copyWith(color: _kCardInk.withValues(alpha: 0.90));

  static TextStyle headline(BuildContext context) => context.eventText
      .style(EventTextKind.displayMd)
      .copyWith(color: context.eventMediaColors.textPrimary);

  static TextStyle body(BuildContext context) => context.eventText
      .style(EventTextKind.bodySmLoose)
      .copyWith(color: _kCardInk.withValues(alpha: 0.80));

  static TextStyle countdownLabel(BuildContext context) => context.eventText
      .style(EventTextKind.badge)
      .copyWith(color: _kCardInk.withValues(alpha: 0.70));

  // Vertical spacing, in logical pixels.
  static double get padTop => 18.h;
  static double get padBottom => 20.h;
  static double get padSide => 18.w;
  static double get tagGap => 24.h;
  static double get bodyGap => 10.h;
  static double get countdownGap => 16.h;
  static double get countdownLabelGap => 8.h;
  static double get timerHeight => 66.h;
  static double get ctaGap => 14.h;
  static double get ctaHeight => 52.h;
}

// Hero poster: full photo; tag, headline and body from the top, the
// countdown/CTA below them. Tappable when actionable.
class _BannerCard extends StatelessWidget {
  final BannerModel banner;
  final ValueChanged<BannerModel> onTap;

  const _BannerCard({required this.banner, required this.onTap});

  static bool _showCta(BannerModel b) =>
      b.isActionable && b.buttonLabel != null;

  @override
  Widget build(BuildContext context) {
    final actionable = banner.isActionable;
    final tag = banner.tag;

    return GestureDetector(
      onTap: actionable ? () => onTap(banner) : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: context.eventMediaColors.bgCanvas),
          _BannerImage(imageUrl: banner.image),
          Padding(
            padding: EdgeInsets.fromLTRB(
              _Copy.padSide,
              _Copy.padTop,
              _Copy.padSide,
              _Copy.padBottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (tag != null) ...[
                  _TagRow(tag: tag),
                  SizedBox(height: _Copy.tagGap),
                ],
                // Tag on top; everything else stacked at the bottom.
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _bannerCopy(
                      context,
                      banner: banner,
                      onCta: _showCta(banner) ? () => onTap(banner) : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// "• 8-10 Nov • Egypt International Exhibition Center": the tag split on
// "·", each part after a small dot; the last part ellipsizes.
class _TagRow extends StatelessWidget {
  final String tag;

  const _TagRow({required this.tag});

  @override
  Widget build(BuildContext context) {
    final parts = tag
        .split('·')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    final style = _Copy.tag(context);
    final dot = Container(
      width: 4.r,
      height: 4.r,
      decoration: BoxDecoration(
        color: _kCardInk.withValues(alpha: 0.52),
        shape: BoxShape.circle,
      ),
    );

    return Row(
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) SizedBox(width: 10.w),
          dot,
          SizedBox(width: 10.w),
          if (i == parts.length - 1)
            Flexible(
              child: Text(
                parts[i],
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          else
            Text(parts[i], style: style, maxLines: 1),
        ],
      ],
    );
  }
}

// Each part only when set, stacked at the bottom of the card (the tag
// stays on top). Countdown and CTA both: body drops to 2 lines and the
// headline scales down to fit.
List<Widget> _bannerCopy(
  BuildContext context, {
  required BannerModel banner,
  VoidCallback? onCta,
}) {
  final headline = banner.headline;
  final body = banner.body;
  final countdownLabel = banner.countdownLabel;
  final hasCta = onCta != null;
  final compact = banner.hasCountdown && hasCta;

  Widget headlineText(String text) => Text(
    text.toUpperCase(),
    maxLines: _Copy.headlineMaxLines,
    overflow: TextOverflow.ellipsis,
    style: _Copy.headline(context),
  );

  return [
    if (headline != null)
      compact
          ? Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: headlineText(headline),
                  ),
                ),
              ),
            )
          : headlineText(headline),
    if (body != null) ...[
      if (headline != null) SizedBox(height: _Copy.bodyGap),
      Text(
        body,
        maxLines: compact ? _Copy.bodyMaxLinesCompact : _Copy.bodyMaxLines,
        overflow: TextOverflow.ellipsis,
        style: _Copy.body(context),
      ),
    ],
    if (banner.hasCountdown) ...[
      SizedBox(height: _Copy.countdownGap),
      if (countdownLabel != null) ...[
        Text(
          countdownLabel.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _Copy.countdownLabel(context),
        ),
        SizedBox(height: _Copy.countdownLabelGap),
      ],
      _CountdownRow(endsAt: banner.endsAt),
    ],
    if (onCta != null) ...[
      SizedBox(height: _Copy.ctaGap),
      _BannerCta(label: banner.buttonLabel!, onTap: onCta),
    ],
  ];
}

// Live countdown to [endsAt]: four equal cells, ticking every second;
// zeros once it has passed.
class _CountdownRow extends StatefulWidget {
  final DateTime? endsAt;

  const _CountdownRow({required this.endsAt});

  @override
  State<_CountdownRow> createState() => _CountdownRowState();
}

class _CountdownRowState extends State<_CountdownRow> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _recompute();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _recompute());
  }

  @override
  void didUpdateWidget(covariant _CountdownRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endsAt != widget.endsAt) _recompute();
  }

  void _recompute() {
    final target = widget.endsAt;
    final next = target == null
        ? Duration.zero
        : target.difference(DateTime.now());
    final clamped = next.isNegative ? Duration.zero : next;
    if (clamped != _remaining && mounted) {
      setState(() => _remaining = clamped);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _pad(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = _remaining;
    final digits = context.eventMediaColors.countdownDigits;

    final cells = [
      (_pad(d.inDays), l10n.homeTimerDays, digits[0]),
      (_pad(d.inHours % 24), l10n.homeTimerHrs, digits[1]),
      (_pad(d.inMinutes % 60), l10n.homeTimerMin, digits[2]),
      (_pad(d.inSeconds % 60), l10n.homeTimerSec, digits[3]),
    ];

    return Row(
      children: [
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0) SizedBox(width: 8.w),
          Expanded(
            child: _TimerCell(
              value: cells[i].$1,
              label: cells[i].$2,
              valueColor: cells[i].$3,
            ),
          ),
        ],
      ],
    );
  }
}

class _TimerCell extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _TimerCell({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      height: _Copy.timerHeight,
      decoration: BoxDecoration(
        color: _kCardInk.withValues(alpha: 0.06),
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: _kCardInk.withValues(alpha: 0.16)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: context.eventText.style(EventTextKind.displaySm).copyWith(color: valueColor),
          ),
          SizedBox(height: 5.h),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            style: context.eventText.style(EventTextKind.badge).copyWith(color: _kCardInk.withValues(alpha: 0.50)),
          ),
        ],
      ),
    );
  }
}

// Full-width orange CTA with a ticket icon and a soft orange glow.
class _BannerCta extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _BannerCta({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final media = context.eventMediaColors;
    final fill = media.actionPrimaryBg;
    final onFill = media.textOnPrimary;
    final radius = context.eventRadii.md;

    return Container(
      height: _Copy.ctaHeight,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: context.eventMediaColors.primaryGlow,
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: fill,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PhosphorIcon(
                  PhosphorIconsFill.ticket,
                  size: 20.r,
                  color: onFill,
                ),
                SizedBox(width: 9.w),
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.eventText.style(EventTextKind.labelLg).copyWith(color: onFill),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
