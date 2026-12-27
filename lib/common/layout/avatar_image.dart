import 'dart:typed_data';

import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Flicker-free user avatar: pending crop bytes, then the network URL,
/// then an icon. Content is only replaced once the replacement is ready.
class AvatarImage extends StatefulWidget {
  final double size;
  final double iconSize;

  const AvatarImage({super.key, required this.size, required this.iconSize});

  @override
  State<AvatarImage> createState() => _AvatarImageState();
}

class _AvatarImageState extends State<AvatarImage> {
  // What is on screen; kept until a real replacement arrives.
  Uint8List? _shownBytes;
  String? _shownUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => theme.colorScheme.primary);

    final provider = context.watch<UserProvider>();
    final pendingBytes = provider.pendingAvatarBytes;
    final networkUrl = provider.user?.avatar;

    // Decide what to show: only advance to a source that exists
    if (pendingBytes != null) {
      // New crop bytes available — latch immediately
      _shownBytes = pendingBytes;
      _shownUrl = null;
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      if (_shownBytes != null) {
        _shownUrl = networkUrl;
      } else {
        _shownUrl = networkUrl;
      }
    } else {
      // Avatar removed: clear everything so the fallback icon shows
      _shownBytes = null;
      _shownUrl = null;
    }

    final double size = widget.size;
    final double iconSize = widget.iconSize;

    final bool hasContent =
        _shownBytes != null || (_shownUrl != null && _shownUrl!.isNotEmpty);

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Container(
          width: size,
          height: size,
          // Only show colored bg when there is truly no image
          color: hasContent ? Colors.transparent : primary,
          child: _buildContent(size, iconSize, primary),
        ),
      ),
    );
  }

  Widget _buildContent(double size, double iconSize, Color primary) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 1. Local bytes (instant)
    if (_shownBytes != null) {
      final bytes = _shownBytes!;
      final networkUrl = _shownUrl;

      if (networkUrl != null && networkUrl.isNotEmpty) {
        // Upload finished: bytes as the base layer, network image fades in
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(bytes, fit: BoxFit.cover),
            AppNetworkImage(
              imageUrl: networkUrl,
              fit: BoxFit.cover,
              width: size,
              height: size,
              fadeInDuration: const Duration(milliseconds: 300),
              // Once the network image frame is ready, clear shownBytes
              // so memory is freed and the widget simplifies.
              imageBuilder: (_, imageProvider) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _shownBytes = null;
                    });
                  }
                });
                return Image(
                  image: imageProvider,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                );
              },
              errorWidget: const SizedBox.shrink(),
            ),
          ],
        );
      }

      // Still uploading — show bytes only
      return Image.memory(bytes, fit: BoxFit.cover, width: size, height: size);
    }

    // 2. Network URL
    if (_shownUrl != null && _shownUrl!.isNotEmpty) {
      return AppNetworkImage(
        imageUrl: _shownUrl,
        fit: BoxFit.cover,
        width: size,
        height: size,
        fadeInDuration: const Duration(milliseconds: 200),
        // Blank (not the icon) while loading; this is a fast cached load.
        placeholder: const SizedBox.shrink(),
        errorWidget: Center(
          child: PhosphorIcon(
            PhosphorIconsBold.user,
            size: iconSize,
            color: context.eventColorOr(
              (p) => p.textOnPrimary,
              fwz: () => AppColors.textOnPrimary,
            ),
          ),
        ),
      );
    }

    // 3. No avatar
    return Center(
      child: PhosphorIcon(
        PhosphorIconsBold.user,
        size: iconSize,
        color: context.eventColorOr((p) => p.textPrimary, fwz: () => isDark ? AppColors.lightText : AppColors.darkText),
      ),
    );
  }
}
