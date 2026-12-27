import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/features/events_home/model/events_home_static.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "Our Events": FWZ brands as an accordion; one panel open at a time.
class OurEventsAccordion extends StatelessWidget {
  final List<EventBrand> brands;
  final int openIndex;
  final ValueChanged<int> onToggle;

  const OurEventsAccordion({
    super.key,
    required this.brands,
    required this.openIndex,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FwzV2SectionHeader(title: l10n.eventsHomeOurEventsTitle),
        SizedBox(height: 12.h),
        for (var i = 0; i < brands.length; i++) ...[
          if (i > 0) SizedBox(height: 10.h),
          _BrandPanel(
            brand: brands[i],
            number: (i + 1).toString().padLeft(2, '0'),
            open: i == openIndex,
            onTap: () => onToggle(i),
          ),
        ],
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  final EventBrand brand;
  final String number;
  final bool open;
  final VoidCallback onTap;

  const _BrandPanel({
    required this.brand,
    required this.number,
    required this.open,
    required this.onTap,
  });

  static const double _collapsed = 92;
  static const double _expanded = 440;

  @override
  Widget build(BuildContext context) {
    final name = brand.name.of(context);
    // CSS transition-delay as an interval of a longer duration.
    final bodyDuration = FwzMotion.accordionBody + FwzMotion.accordionBodyDelay;
    final bodyCurve = Interval(
      FwzMotion.accordionBodyDelay.inMilliseconds / bodyDuration.inMilliseconds,
      1,
      curve: FwzMotion.standard,
    );

    return Semantics(
      button: true,
      expanded: open,
      label: name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: FwzMotion.accordion,
          curve: FwzMotion.standard,
          height: (open ? _expanded : _collapsed).h,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(FwzRadius.card.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: FwzColors.plum),
                AnimatedOpacity(
                  opacity: open ? 1 : 0.4,
                  duration: FwzMotion.accordionBody,
                  child: AnimatedScale(
                    scale: open ? 1.08 : 1,
                    duration: FwzMotion.accordionZoom,
                    curve: Curves.linear,
                    child: Image.asset(
                      brand.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          FwzColors.deep.withValues(alpha: 0.96),
                          FwzColors.deep.withValues(alpha: 0.96),
                          FwzColors.deep.withValues(alpha: 0.25),
                          FwzColors.deep.withValues(alpha: 0.5),
                        ],
                        stops: const [0, 0.12, 0.75, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 4,
                  child: ColoredBox(color: brand.accent),
                ),
                // Header row
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: _collapsed.h,
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(22.w, 4.h, 18.w, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          number,
                          style: FwzText.heading(
                            context,
                            size: 16,
                            color: brand.accent,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            FwzText.upper(name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FwzText.heading(
                              context,
                              size: 24,
                              height: 1,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: FwzMotion.accordionBody,
                          curve: FwzMotion.standard,
                          child: Icon(
                            Icons.expand_more,
                            size: 24.r,
                            color: brand.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Body
                PositionedDirectional(
                  start: 22.w,
                  end: 22.w,
                  bottom: 22.h,
                  child: IgnorePointer(
                    ignoring: !open,
                    child: AnimatedOpacity(
                      opacity: open ? 1 : 0,
                      duration: bodyDuration,
                      curve: bodyCurve,
                      child: AnimatedSlide(
                        offset: open ? Offset.zero : const Offset(0, 0.08),
                        duration: bodyDuration,
                        curve: bodyCurve,
                        child: _BrandBody(brand: brand, name: name),
                      ),
                    ),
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

class _BrandBody extends StatelessWidget {
  final EventBrand brand;
  final String name;

  const _BrandBody({required this.brand, required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: brand.accent,
            borderRadius: BorderRadius.circular(FwzRadius.chip.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          child: Text(
            FwzText.upper(brand.kicker.of(context)),
            style: FwzText.text(
              context,
              size: 11,
              weight: FontWeight.w700,
              letterSpacing: 1.5,
              color: brand.onAccent,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          FwzText.upper(name),
          style: FwzText.heading(
            context,
            size: 38,
            height: 1,
            letterSpacing: -1,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          brand.description.of(context),
          style: FwzText.text(
            context,
            size: 14,
            height: 1.5,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}
