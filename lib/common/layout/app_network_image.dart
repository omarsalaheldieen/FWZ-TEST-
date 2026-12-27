import 'package:cached_network_image/cached_network_image.dart';
import 'package:fwz/common/layout/ticket_image_placeholder.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:material_ui/material_ui.dart';

/// The app's remote image: resolves the URL, shows a shimmer while loading
/// and a fallback for null/empty URLs or errors. Disk-cached.
class AppNetworkImage extends StatelessWidget {
  /// Raw API URL (relative or absolute); null/empty shows the fallback.
  final String? imageUrl;

  /// Render size; pass already-scaled values (.r/.w/.h).
  final double? width;
  final double? height;

  final BoxFit fit;

  /// Corner radius to clip to. Ignored when [shape] is [BoxShape.circle].
  final BorderRadius? borderRadius;

  final BoxShape shape;

  /// Overrides the default shimmer placeholder.
  final Widget? placeholder;

  /// Overrides the default [TicketImagePlaceholder] fallback — used for
  /// null/empty URLs AND load failures.
  final Widget? errorWidget;

  final Duration fadeInDuration;

  /// Passthrough to CachedNetworkImage.imageBuilder, for call sites that
  /// react when the image is ready (e.g. AvatarImage).
  final Widget Function(BuildContext context, ImageProvider imageProvider)?
  imageBuilder;

  /// Decodes at about the display size instead of the source size (less
  /// memory and decode work); false keeps the full source resolution.
  final bool enableMemCacheDownsampling;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.placeholder,
    this.errorWidget,
    this.fadeInDuration = const Duration(milliseconds: 250),
    this.imageBuilder,
    this.enableMemCacheDownsampling = true,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = resolveImageUrl(imageUrl);
    final fallback = errorWidget ?? const TicketImagePlaceholder();

    Widget content;

    if (resolved == null) {
      content = fallback;
    } else {
      final memCacheWidth = enableMemCacheDownsampling
          ? _decodeWidth(context)
          : null;

      final defaultRadius = shape == BoxShape.circle
          ? (width ?? 40) / 2
          : (borderRadius?.topLeft.x ?? 8);

      content = CachedNetworkImage(
        key: ValueKey(resolved),
        imageUrl: resolved,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: fadeInDuration,
        memCacheWidth: memCacheWidth,
        imageBuilder: imageBuilder == null
            ? null
            : (ctx, provider) => imageBuilder!(ctx, provider),
        placeholder: (_, _) =>
            placeholder ??
            ShimmerBox(
              width: width ?? double.infinity,
              height: height ?? double.infinity,
              borderRadius: defaultRadius,
            ),
        errorWidget: (_, _, _) => fallback,
      );
    }

    if (shape == BoxShape.circle) {
      return ClipOval(child: content);
    }
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }

  /// Decode width in pixels. Only the width is bounded, so ResizeImage keeps
  /// the source aspect ratio; never above the screen's longest side.
  int? _decodeWidth(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).longestSide;
    final w = width;
    final h = height;
    var side = screen;
    if (w != null && h != null && w.isFinite && h.isFinite) {
      // Cover crops the source: headroom keeps a wider or taller one sharp.
      final box = (w > h ? w : h) * (fit == BoxFit.cover ? 2 : 1);
      if (box < side) side = box;
    }
    final px = (side * MediaQuery.devicePixelRatioOf(context)).round();
    return px > 0 ? px : null;
  }
}
