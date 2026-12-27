import 'package:fwz/data/models/prize/prize_selection_invalid_item.dart';
import 'package:fwz/l10n/app_localizations.dart';

/// Why [item] was rejected, worded for the prize [title].
String prizeInvalidItemMessage(
  PrizeSelectionInvalidItem item,
  String title,
  AppLocalizations l10n,
) {
  if (item.code == PrizeSelectionInvalidItem.maxPerUserExceeded &&
      item.maxPerUser != null &&
      item.alreadyClaimed != null) {
    return l10n.prizesSelectionInvalidMaxPerUser(
      item.alreadyClaimed!,
      item.maxPerUser!,
      title,
    );
  }
  // Stock ran out between the draft add and the save
  if (item.code == PrizeSelectionInvalidItem.insufficientStock &&
      item.remaining != null) {
    return l10n.prizesSelectionInvalidInsufficientStock(item.remaining!, title);
  }
  // Unknown codes get the generic copy
  return l10n.prizesSelectionInvalidGeneric(title);
}
