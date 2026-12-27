import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/data/models/banner/banner_model.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Events home hero of the global banners: crossfading slides with tag,
/// headline, body, optional countdown and CTA, auto-advance and swipe.
class EventsHeroCarousel extends StatefulWidget {
  final List<BannerModel> banners;

  /// Whether a banner's tap/CTA does something (its action resolves).
  final bool Function(BannerModel banner) canOpen;
  final ValueChanged<BannerModel> onOpen;

  const EventsHeroCarousel({
    super.key,
    required this.banners,
    required this.canOpen,
    required this.onOpen,
  });

  static const double height = 340;

  @override
  State<EventsHeroCarousel> createState() => _EventsHeroCarouselState();
}

class _EventsHeroCarouselState extends State<EventsHeroCarousel>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  Timer? _autoTimer;
  Timer? _sheenDelay;

  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: FwzMotion.heroSheen,
  );

  @override
  void initState() {
    super.initState();
    _playSheen(const Duration(milliseconds: 150));
    _restartAutoAdvance();
  }

  @override
  void didUpdateWidget(EventsHeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.banners.length) _index = 0;
    if (oldWidget.banners.length != widget.banners.length) {
      _restartAutoAdvance();
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _sheenDelay?.cancel();
    _sheen.dispose();
    super.dispose();
  }

  void _restartAutoAdvance() {
    _autoTimer?.cancel();
    if (widget.banners.length < 2) return;
    _autoTimer = Timer.periodic(
      FwzMotion.heroAutoAdvance,
      (_) => _goTo((_index + 1) % widget.banners.length, restartTimer: false),
    );
  }

  void _playSheen(Duration delay) {
    _sheenDelay?.cancel();
    _sheen.value = 0;
    _sheenDelay = Timer(delay, () {
      if (mounted) _sheen.forward(from: 0);
    });
  }

  void _goTo(int index, {bool restartTimer = true}) {
    if (!mounted || widget.banners.isEmpty) return;
    final next = index % widget.banners.length;
    if (next == _index) return;
    setState(() => _index = next);
    _playSheen(const Duration(milliseconds: 100));
    if (restartTimer) _restartAutoAdvance();
  }

  void _onSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 200 || widget.banners.length < 2) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = rtl ? velocity > 0 : velocity < 0;
    final length = widget.banners.length;
    _goTo(forward ? _index + 1 : _index - 1 + length);
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    if (banners.isEmpty) return const SizedBox.shrink();
    final banner = banners[_index];
    final actionable = widget.canOpen(banner);

    return GestureDetector(
      onTap: actionable ? () => widget.onOpen(banner) : null,
      onHorizontalDragEnd: _onSwipe,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: EventsHeroCarousel.height.h,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(FwzRadius.card.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: FwzColors.plum),
              for (var i = 0; i < banners.length; i++)
                AnimatedOpacity(
                  opacity: i == _index ? 1 : 0,
                  duration: FwzMotion.heroFade,
                  curve: FwzMotion.standard,
                  child: _HeroImage(url: banners[i].image),
                ),
              const _HeroGradient(),
              const IgnorePointer(
                child: CustomPaint(painter: _ScanlinePainter()),
              ),
              _Sheen(animation: _sheen),
              PositionedDirectional(
                top: 12.r,
                start: 12.r,
                child: const FwzCornerBracket(topStart: true),
              ),
              PositionedDirectional(
                bottom: 12.r,
                end: 12.r,
                child: const FwzCornerBracket(topStart: false),
              ),
              PositionedDirectional(
                start: 20.w,
                end: 20.w,
                bottom: 20.h,
                child: _HeroContent(
                  banner: banner,
                  index: _index,
                  count: banners.length,
                  onOpen: actionable ? () => widget.onOpen(banner) : null,
                  onDot: _goTo,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  final String? url;

  const _HeroImage({required this.url});

  @override
  Widget build(BuildContext context) {
    // AppNetworkImage resolves the URL; a missing or broken image shows the
    // brand fallback, a loading one the theme shimmer (card-sized).
    return AppNetworkImage(
      imageUrl: url,
      placeholder: const ShimmerBox(
        width: double.infinity,
        height: double.infinity,
        borderRadius: 0,
      ),
      errorWidget: const _HeroFallback(),
    );
  }
}

/// Banner-less events: brand gradient with a faint wordmark.
class _HeroFallback extends StatelessWidget {
  const _HeroFallback();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3D2A63), FwzColors.plum, FwzColors.deep],
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.35),
        child: Opacity(
          opacity: 0.12,
          child: SvgPicture.asset(
            'assets/images/fwz_wordmark.svg',
            width: 180.w,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}

/// linear-gradient(0deg, deep .98 30%, deep .2 75%, deep .4)
class _HeroGradient extends StatelessWidget {
  const _HeroGradient();

  @override
  Widget build(BuildContext context) {
    const deep = FwzColors.deep;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              deep.withValues(alpha: 0.98),
              deep.withValues(alpha: 0.98),
              deep.withValues(alpha: 0.2),
              deep.withValues(alpha: 0.4),
            ],
            stops: const [0, 0.3, 0.75, 1],
          ),
        ),
      ),
    );
  }
}

/// 1px white lines every 4px at 2.5% opacity.
class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.025);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter oldDelegate) => false;
}

/// Skewed green light band plus a pink edge line sweeping left to right.
class _Sheen extends StatelessWidget {
  final Animation<double> animation;

  const _Sheen({required this.animation});

  static final _skew = Matrix4.skewX(-20 * math.pi / 180);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final t = animation.value;
              if (t == 0 || t == 1) return const SizedBox.shrink();
              final eased = FwzMotion.sheen.transform(t);
              // left: -30% → 140% of the card width
              final left = (-0.3 + 1.7 * eased) * w;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: left,
                    top: -0.1 * h,
                    width: 0.22 * w,
                    height: 1.2 * h,
                    child: Transform(
                      transform: _skew,
                      alignment: Alignment.center,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              FwzColors.green.withValues(alpha: 0),
                              FwzColors.green.withValues(alpha: 0.28),
                              FwzColors.green.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: left + 0.2 * w,
                    top: 0,
                    bottom: 0,
                    width: 4,
                    child: Transform(
                      transform: _skew,
                      alignment: Alignment.center,
                      child: const ColoredBox(color: FwzColors.pink),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _HeroContent extends StatelessWidget {
  final BannerModel banner;
  final int index;
  final int count;

  /// Null when the banner has no action (no CTA then).
  final VoidCallback? onOpen;
  final ValueChanged<int> onDot;

  const _HeroContent({
    required this.banner,
    required this.index,
    required this.count,
    required this.onOpen,
    required this.onDot,
  });

  @override
  Widget build(BuildContext context) {
    final tag = banner.tag;
    final headline = banner.headline;
    final body = banner.body;
    final buttonLabel = banner.buttonLabel;
    final countdown = banner.hasCountdown;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tag != null) ...[
          FwzLiveTag(label: tag, pulse: false),
          SizedBox(height: 12.h),
        ],
        if (headline != null)
          Text(
            FwzText.upper(headline),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: FwzText.heading(
              context,
              size: 30,
              height: 1.1,
              color: Colors.white,
            ),
          ),
        if (body != null) ...[
          SizedBox(height: 6.h),
          Text(
            body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: FwzText.text(
              context,
              size: 13,
              height: 1.4,
              weight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
        if (countdown) ...[
          SizedBox(height: 12.h),
          if (banner.countdownLabel != null) ...[
            Text(
              FwzText.upper(banner.countdownLabel!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FwzText.text(
                context,
                size: 11,
                weight: FontWeight.w900,
                letterSpacing: 1.2,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            SizedBox(height: 6.h),
          ],
          FwzCountdown(key: ValueKey(banner.id), target: banner.endsAt!),
        ],
        if (buttonLabel != null && onOpen != null) ...[
          SizedBox(height: 12.h),
          fwzActionButton(context, label: buttonLabel, onPressed: onOpen),
        ],
        if (count > 1) ...[
          SizedBox(height: 12.h),
          _HeroDots(index: index, count: count, onTap: onDot),
        ],
      ],
    );
  }
}

/// Indicator bars: the active one is three times wider.
class _HeroDots extends StatelessWidget {
  final int index;
  final int count;
  final ValueChanged<int> onTap;

  const _HeroDots({
    required this.index,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gap = 6.w;
    return LayoutBuilder(
      builder: (context, constraints) {
        final unit = (constraints.maxWidth - gap * (count - 1)) / (count + 2);
        return Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) SizedBox(width: gap),
              GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: AnimatedContainer(
                    duration: FwzMotion.dots,
                    curve: FwzMotion.standard,
                    width: i == index ? unit * 3 : unit,
                    height: 3,
                    decoration: BoxDecoration(
                      color: i == index
                          ? FwzColors.green
                          : Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
