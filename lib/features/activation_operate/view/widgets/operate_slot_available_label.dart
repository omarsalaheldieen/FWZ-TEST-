import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "N/capacity SLOT AVAILABLE" label; numbers come from the view model.
class OperateSlotAvailableLabel extends StatelessWidget {
  final int available;
  final int capacity;
  final Color color;

  const OperateSlotAvailableLabel({
    super.key,
    required this.available,
    required this.capacity,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Text(
      l10n.operateSlotAvailable(available, capacity),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12.sp, color: color),
    );
  }
}
