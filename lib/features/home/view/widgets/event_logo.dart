import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:material_ui/material_ui.dart';

/// The event's logo for the current mode in [width]×[height]: the FWZ
/// mark without a logo, a shimmer while loading, empty on failure.
class EventLogo extends StatelessWidget {
  /// Null while the event itself hasn't loaded.
  final EventModel? event;
  final double width;
  final double height;

  /// Where the logo (or FWZ mark) sits inside its box when narrower than it.
  final AlignmentGeometry alignment;

  const EventLogo({
    super.key,
    required this.event,
    this.width = 70,
    this.height = 64,
    this.alignment = AlignmentDirectional.centerStart,
  });

  @override
  Widget build(BuildContext context) {
    // ShimmerBox scales its own size: pass design units.
    final skeleton = ShimmerBox(
      width: width,
      height: height,
      borderRadius: context.eventRadius.md,
    );
    final current = event;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final url = current?.logoFor(isDark: isDark);

    Widget child;
    if (current == null) {
      child = skeleton;
    } else if (url == null) {
      final mark = (height * 0.6).r;
      child = Align(
        alignment: alignment,
        child: SvgPicture.asset(
          'assets/images/fwz_logo.svg',
          width: mark,
          height: mark,
          colorFilter: ColorFilter.mode(
            context.eventColors.actionPrimaryBg,
            BlendMode.srcIn,
          ),
        ),
      );
    } else {
      child = AppNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        width: width.w,
        height: height.h,
        placeholder: skeleton,
        imageBuilder: (context, provider) => Image(
          image: provider,
          fit: BoxFit.contain,
          alignment: alignment,
          width: width.w,
          height: height.h,
        ),
        // A broken logo leaves the space empty (no FWZ mark).
        errorWidget: const SizedBox.shrink(),
      );
    }
    return SizedBox(width: width.w, height: height.h, child: child);
  }
}
