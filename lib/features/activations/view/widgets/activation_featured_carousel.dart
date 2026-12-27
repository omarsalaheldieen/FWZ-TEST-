import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/view/widgets/activation_hero_card.dart';
import 'package:material_ui/material_ui.dart';

/// Featured carousel: one card per page, edge-to-edge swipe, dots below.
class ActivationFeaturedCarousel extends StatefulWidget {
  final List<ActivationModel> featured;
  final ValueChanged<ActivationModel> onTap;

  const ActivationFeaturedCarousel({
    super.key,
    required this.featured,
    required this.onTap,
  });

  @override
  State<ActivationFeaturedCarousel> createState() =>
      _ActivationFeaturedCarouselState();
}

class _ActivationFeaturedCarouselState
    extends State<ActivationFeaturedCarousel> {
  late final PageController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final ink = context.eventColors.textPrimary;
    final count = widget.featured.length;

    return Column(
      children: [
        SizedBox(
          height: 193.h,
          // Removes Android's overscroll glow across the full-width carousel.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(overscroll: false),
            child: PageView.builder(
              controller: _controller,
              onPageChanged: _onPageChanged,
              itemCount: count,
              itemBuilder: (context, index) {
                final a = widget.featured[index];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: ActivationHeroCard(
                    activation: a,
                    onTap: () => widget.onTap(a),
                  ),
                );
              },
            ),
          ),
        ),
        if (count > 1) ...[
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              count,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: EdgeInsets.symmetric(horizontal: 3.5.w),
                width: i == _currentIndex ? 20.w : 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  borderRadius: i == _currentIndex
                      ? context.eventRadii.full
                      : context.eventRadii.xxs,
                  color: i == _currentIndex
                      ? context.eventColors.actionPrimaryBg
                      : ink.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
