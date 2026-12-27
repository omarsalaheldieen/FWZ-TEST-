import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Blue info note (FWZ staff screens): icon tile + bold message.
class StaffInfoCard extends StatelessWidget {
  final String message;

  const StaffInfoCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final p = context.fwz;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: FwzColors.infoFill.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(FwzRadius.button.r),
        border: Border.all(color: FwzColors.info),
        boxShadow: [
          BoxShadow(
            color: FwzColors.info.withValues(alpha: 0.25),
            blurRadius: 0,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: FwzColors.infoFill.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(FwzRadius.button.r),
            ),
            child: Icon(
              PhosphorIconsRegular.info,
              size: 28.r,
              color: FwzColors.info,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: p.infoInk,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
