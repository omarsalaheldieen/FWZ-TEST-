import 'package:fwz/data/models/prize/prize_selection_invalid_item.dart';
import 'package:fwz/features/prizes/model/prize_invalid_item_message.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Red alert naming every invalid basket line, on the grid and the request
/// screen.
class PrizesInvalidItemsAlert extends StatelessWidget {
  final List<PrizeSelectionInvalidItem> items;
  final String Function(String prizeId) prizeTitleFor;

  const PrizesInvalidItemsAlert({
    super.key,
    required this.items,
    required this.prizeTitleFor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PrizesInlineAlert(
      tone: PrizesAlertTone.danger,
      title: l10n.prizesSelectionInvalidTitle,
      message: [
        for (final item in items)
          prizeInvalidItemMessage(item, prizeTitleFor(item.prizeId), l10n),
      ].join('\n'),
    );
  }
}
