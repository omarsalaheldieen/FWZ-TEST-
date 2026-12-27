import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/features/staff_home/model/staff_action.dart';
import 'package:fwz/features/staff_home/view_model/staff_home_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff job card with a staggered fade/slide-in entrance (implicit
/// animations only) and a press scale; taps go to StaffHomeViewModel.onJobTap.
class StaffJobCard extends StatefulWidget {
  final StaffAction action;

  /// List position, used only to stagger the entrance (index * 100ms, capped
  /// at 6 steps); 0 means no delay.
  final int index;

  const StaffJobCard({super.key, required this.action, this.index = 0});

  @override
  State<StaffJobCard> createState() => _StaffJobCardState();
}

class _StaffJobCardState extends State<StaffJobCard> {
  static const _entranceDuration = Duration(milliseconds: 450);
  static const _pressDuration = Duration(milliseconds: 130);
  static const _staggerStepMs = 100;
  static const _maxStaggerSteps = 6;

  bool _visible = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    final steps = widget.index.clamp(0, _maxStaggerSteps);
    Future.delayed(Duration(milliseconds: steps * _staggerStepMs), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final borderColor = theme.colorScheme.outline;

    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: _entranceDuration,
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.3),
        duration: _entranceDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: _pressDuration,
          curve: Curves.easeOut,
          child: InkWell(
            onTap: () => context.read<StaffHomeViewModel>().onJobTap(
              context,
              widget.action,
            ),
            onTapDown: (_) => _setPressed(true),
            onTapCancel: () => _setPressed(false),
            onTapUp: (_) => _setPressed(false),
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.action.icon, color: primary, size: 22.r),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.action.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.action.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    PhosphorIconsBold.arrowRight,
                    size: 16.r,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
