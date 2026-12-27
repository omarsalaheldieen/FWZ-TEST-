import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/features/onboarding/model/onboarding_model.dart';
import 'package:fwz/features/onboarding/view_model/onboarding_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Story-poster onboarding: full-bleed photo, progress bars, big headline.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => OnboardingViewModel(ctx.read<AppStateProvider>()),
      child: const _OnboardingBody(),
    );
  }
}

/// Poster colours: the photo layout is dark in both display modes.
final _ink = FwzTheme.colors(Brightness.dark).ink;
final _inkMuted = FwzTheme.colors(Brightness.dark).inkMuted;

class _OnboardingBody extends StatelessWidget {
  const _OnboardingBody();

  /// Current fractional page, so photos, bars and text follow the finger.
  static double _page(OnboardingViewModel vm) {
    final controller = vm.pageController;
    if (controller.hasClients && controller.position.haveDimensions) {
      return controller.page ?? vm.currentIndex.toDouble();
    }
    return vm.currentIndex.toDouble();
  }

  Future<void> _finish(BuildContext context, OnboardingViewModel vm) async {
    final router = GoRouter.of(context);
    await vm.complete();
    router.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    final pages = vm.getPages(context);
    final isLast = vm.isLast(pages.length);

    return Scaffold(
      backgroundColor: FwzColors.deep,
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: vm.pageController,
                builder: (context, _) =>
                    _PhotoSlider(pages: pages, page: _page(vm)),
              ),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: _Scrim())),

          // Swipe area
          Positioned.fill(
            child: PageView.builder(
              controller: vm.pageController,
              itemCount: pages.length,
              onPageChanged: vm.onPageChanged,
              itemBuilder: (_, _) => const SizedBox.expand(),
            ),
          ),

          Positioned.fill(
            child: AppSafeArea(
              pinnedButton: true,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    SizedBox(height: 4.h),
                    IgnorePointer(
                      child: AnimatedBuilder(
                        animation: vm.pageController,
                        builder: (context, _) => _StoryProgress(
                          count: pages.length,
                          page: _page(vm),
                        ),
                      ),
                    ),
                    SizedBox(height: 13.h),
                    _TopBar(
                      onSkip: isLast
                          ? () => _finish(context, vm)
                          : () => vm.skip(pages.length),
                    ),
                    const Spacer(),
                    IgnorePointer(
                      child: AnimatedBuilder(
                        animation: vm.pageController,
                        builder: (context, _) =>
                            _SlideText(pages: pages, page: _page(vm)),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    SizedBox(
                      height: 56.h,
                      child: AnimatedSwitcher(
                        duration: FwzMotion.dots,
                        switchInCurve: FwzMotion.standard,
                        switchOutCurve: FwzMotion.standard,
                        child: isLast
                            ? _ExploreButton(
                                key: const ValueKey('explore'),
                                onTap: () => _finish(context, vm),
                              )
                            : _CounterRow(
                                key: const ValueKey('counter'),
                                index: vm.currentIndex,
                                count: pages.length,
                                onNext: () => vm.nextPage(pages.length),
                              ),
                      ),
                    ),
                    SizedBox(height: 28.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Photos
class _PhotoSlider extends StatelessWidget {
  final List<OnboardingPageModel> pages;
  final double page;

  const _PhotoSlider({required this.pages, required this.page});

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Photo covers the top 640 of the 844 design height.
        return ClipRect(
          child: Stack(
            children: List.generate(pages.length, (index) {
              final delta = index - page;
              if (delta.abs() >= 1) return const SizedBox.shrink();
              return Positioned(
                top: 0,
                left: 0,
                width: width,
                height: 620.h,
                child: Transform.translate(
                  offset: Offset((rtl ? -delta : delta) * width, 0),
                  child: Image.asset(
                    pages[index].imagePath,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _Scrim extends StatelessWidget {
  const _Scrim();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            FwzColors.deep.withValues(alpha: 0.55),
            FwzColors.deep.withValues(alpha: 0),
            FwzColors.deep.withValues(alpha: 0.30),
            FwzColors.deep,
          ],
          stops: const [0, 0.22, 0.45, 0.70],
        ),
      ),
    );
  }
}

// Progress bars
class _StoryProgress extends StatelessWidget {
  final int count;
  final double page;

  const _StoryProgress({required this.count, required this.page});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (index) {
        final fill = (page - index + 1).clamp(0.0, 1.0);
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              end: index == count - 1 ? 0 : 6.w,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2.r),
              child: SizedBox(
                height: 3.h,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ColoredBox(color: _ink.withValues(alpha: 0.28)),
                    ),
                    FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: fill,
                      heightFactor: 1,
                      child: const ColoredBox(color: FwzColors.pink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// Top bar
class _TopBar extends StatelessWidget {
  final VoidCallback onSkip;

  const _TopBar({required this.onSkip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 24.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IgnorePointer(
            child: Text(
              'FWZ',
              style: FwzText.heading(context, size: 18, color: FwzColors.pink),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSkip,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Text(
                l10n.skip,
                style: FwzText.text(
                  context,
                  size: 14,
                  weight: FontWeight.w500,
                  color: _ink.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Headline and body
class _SlideText extends StatelessWidget {
  final List<OnboardingPageModel> pages;
  final double page;

  const _SlideText({required this.pages, required this.page});

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final current = page.round().clamp(0, pages.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        return ClipRect(
          child: Stack(
            children: [
              // Sizes the block to the current slide
              Opacity(opacity: 0, child: _SlideCopy(data: pages[current])),
              for (var index = 0; index < pages.length; index++)
                if ((index - page).abs() < 1)
                  Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(
                        (rtl ? -(index - page) : index - page) * width,
                        0,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.bottomStart,
                        child: _SlideCopy(data: pages[index]),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _SlideCopy extends StatelessWidget {
  final OnboardingPageModel data;

  const _SlideCopy({required this.data});

  @override
  Widget build(BuildContext context) {
    final lines = data.title.split('\n');
    final headline = FwzText.heading(context, size: 51, height: 62 / 51);

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines.length; i++)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                FwzText.upper(lines[i]),
                maxLines: 1,
                style: headline.copyWith(
                  color: i == lines.length - 1 && lines.length > 1
                      ? FwzColors.pink
                      : _ink,
                ),
              ),
            ),
          SizedBox(height: 16.h),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 320.w),
            child: Text(
              data.description,
              style: FwzText.text(
                context,
                size: 16,
                height: 24 / 16,
                color: _inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Bottom actions
class _CounterRow extends StatelessWidget {
  final int index;
  final int count;
  final VoidCallback onNext;

  const _CounterRow({
    super.key,
    required this.index,
    required this.count,
    required this.onNext,
  });

  static String _two(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _two(index + 1),
                style: FwzText.heading(context, size: 22, color: _ink),
              ),
              TextSpan(
                text: ' / ${_two(count)}',
                style: FwzText.text(
                  context,
                  size: 14,
                  weight: FontWeight.w600,
                  color: _ink.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
          textDirection: TextDirection.ltr,
        ),
        GestureDetector(
          onTap: onNext,
          child: Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: FwzColors.green,
              borderRadius: BorderRadius.circular(FwzRadius.button.r),
              boxShadow: [
                BoxShadow(
                  color: FwzColors.green.withValues(alpha: 0.45),
                  blurRadius: 24.r,
                  offset: Offset(0, 8.h),
                ),
              ],
            ),
            child: Icon(
              rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
              color: FwzColors.deep,
              size: 24.sp,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExploreButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ExploreButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: double.infinity,
        height: 48.h,
        child: Material(
          color: FwzColors.green,
          borderRadius: BorderRadius.circular(FwzRadius.button.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(FwzRadius.button.r),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.onboardingExploreEvents,
                  style: FwzText.text(
                    context,
                    size: 16,
                    weight: FontWeight.w600,
                    color: FwzColors.deep,
                  ),
                ),
                SizedBox(width: 12.w),
                Icon(
                  rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                  color: FwzColors.deep,
                  size: 20.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
