import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:material_ui/material_ui.dart';

/// Platform filter chips built from the catalog's platforms; tap the
/// selected chip again to clear the filter.
class ActivationPlatformChips extends StatelessWidget {
  final List<String> platforms;
  final String? selected;
  final ValueChanged<String?> onSelect;

  const ActivationPlatformChips({
    super.key,
    required this.platforms,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (platforms.isEmpty) return const SizedBox.shrink();

    return ListView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      children: [
        for (final platform in platforms) ...[
          _PlatformChip(
            platform: platform,
            selected: platform == selected,
            onTap: () => onSelect(platform),
          ),
          SizedBox(width: 8.w),
        ],
      ],
    );
  }
}

class _PlatformChip extends StatelessWidget {
  final String platform;
  final bool selected;
  final VoidCallback onTap;

  const _PlatformChip({
    required this.platform,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = context.eventColors.actionPrimaryBg;
    final subText = context.eventColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 34.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          border: Border.all(color: primary, width: 1),
          borderRadius: context.eventRadii.full,
        ),
        alignment: Alignment.center,
        child: Text(
          platform.activationPlatformLabel,
          style: context.eventText.style(EventTextKind.bodySm).copyWith(color: selected ? context.eventColors.textOnPrimary : subText),
        ),
      ),
    );
  }
}
