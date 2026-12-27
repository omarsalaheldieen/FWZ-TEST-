import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Drive file id of the venue map image. A new upload (not an in-place edit)
/// needs this id updated.
const String _driveMapFileId = '1rZwp9XlJsvtbjUBHnKLNjcDDqDAF4oQj';

/// Requested width from Drive's thumbnail endpoint (it never upscales).
const int _driveImageSize = 2000;

/// Venue map: a Drive-hosted image (fresh each visit), rotated for landscape
/// and zoomable; the bundled map is the fallback.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  // Built once per visit, so the cache-buster changes only between visits.
  late final String _mapImageUrl =
      'https://drive.google.com/thumbnail'
      '?id=$_driveMapFileId'
      '&sz=w$_driveImageSize'
      '&t=${DateTime.now().millisecondsSinceEpoch}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: AppSafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: TopActions(
                showBackButton: true,
                title: l10n.venueMapTitle,
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Center(
                  // Rotated for the portrait-only app; RotatedBox so
                  // BoxFit.contain fits the rotated bounds.
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: SizedBox.expand(
                      child: AppNetworkImage(
                        imageUrl: _mapImageUrl,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
