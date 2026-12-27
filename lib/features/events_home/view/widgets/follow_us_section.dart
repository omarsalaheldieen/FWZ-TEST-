import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/features/events_home/model/events_home_static.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Follow us": six brand-colored social tiles.
class FollowUsSection extends StatelessWidget {
  final List<SocialLink> links;

  const FollowUsSection({super.key, required this.links});

  Future<void> _open(SocialLink link) async {
    try {
      await launchUrl(
        Uri.parse(link.url),
        mode: LaunchMode.externalApplication,
      );
    } catch (e, st) {
      AppLogger().error('[FollowUsSection] launch failed', e, st);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gap = 8.w;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FwzV2SectionHeader(title: l10n.eventsHomeFollowUs),
        SizedBox(height: 12.h),
        Row(
          children: [
            for (var i = 0; i < links.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: Semantics(
                  button: true,
                  label: links[i].name,
                  child: GestureDetector(
                    onTap: () => _open(links[i]),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      height: 48.h,
                      child: FwzRoundedBox(
                        radius: FwzRadius.button,
                        color: links[i].background,
                        child: Center(
                          child: SvgPicture.string(
                            links[i].svg,
                            width: 22.r,
                            height: 22.r,
                            colorFilter: ColorFilter.mode(
                              links[i].foreground,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
