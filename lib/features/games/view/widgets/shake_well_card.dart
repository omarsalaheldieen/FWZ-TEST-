import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:fwz/features/games/view_model/shake_well_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// "Play": icon, best score and start button of SHAKE WELL.
class ShakeWellCard extends StatelessWidget {
  const ShakeWellCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ShakeWellViewModel>(
      create: (_) => ShakeWellViewModel(),
      child: const _CardView(),
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView();

  static const _icon = AssetImage('assets/games/shake_well/icon.webp');

  // Written as on the game's page, also in Arabic
  static final _digits = NumberFormat.decimalPattern('en');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = FwzPalette.of(context);
    final vm = context.watch<ShakeWellViewModel>();
    // Another account has another best score.
    context.watch<AppStateProvider>();
    final best = vm.bestScore;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FwzV2SectionHeader(title: l10n.shakeWellCardTitle),
        SizedBox(height: 12.h),
        GestureDetector(
          onTap: () => vm.play(context),
          behavior: HitTestBehavior.opaque,
          child: FwzRoundedBox(
            radius: FwzRadius.card,
            color: palette.surface,
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      FwzRoundedBox(
                        radius: FwzRadius.card,
                        child: Image(
                          image: _icon,
                          width: 100.r,
                          height: 100.r,
                          excludeFromSemantics: true,
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SHAKE WELL',
                              style: FwzText.heading(
                                context,
                                size: 22,
                                color: palette.ink,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              l10n.shakeWellCardText,
                              style: FwzText.text(
                                context,
                                size: 13,
                                color: palette.inkAlpha(0.65),
                              ),
                            ),
                            if (best != null) ...[
                              SizedBox(height: 4.h),
                              Text(
                                l10n.shakeWellCardBest(_digits.format(best)),
                                style: FwzText.text(
                                  context,
                                  size: 13,
                                  weight: FontWeight.w700,
                                  color: palette.accentInk,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  fwzActionButton(
                    context,
                    label: l10n.shakeWellCardPlay,
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => vm.play(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
