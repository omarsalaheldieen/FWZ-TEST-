import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class CartAppBar extends StatelessWidget {
  final String title;

  const CartAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 32.r,
              height: 32.r,
              decoration: BoxDecoration(
                border: Border.all(color: context.eventColors.borderDefault, width: 1),
                borderRadius: context.eventRadii.full,
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.arrowLeft,
                  size: 18.r,
                  color: context.eventColors.textSecondary,
                ),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            title,
            style: context.eventText.style(EventTextKind.displayMd),
          ),
        ],
      ),
    );
  }
}
