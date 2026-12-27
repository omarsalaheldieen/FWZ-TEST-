import 'package:fwz/data/models/entry_scan/entry_scan_result_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Maps an entry scan's reasonCode (a 200-response field, not an AppError)
/// to the result sheet's headline (mapTitle) and explanation (mapMessage).
class EntryScanReasonMapper {
  EntryScanReasonMapper._();

  static String mapTitle(String? reasonCode, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (reasonCode) {
      case ScanReasonCode.noUser:
      case ScanReasonCode.noTicket:
        return l.scanTitleNotFound;
      case ScanReasonCode.wrongEvent:
        return l.scanTitleWrongEvent;
      case ScanReasonCode.wrongDay:
        return l.scanTitleWrongDay;
      case ScanReasonCode.outsideScanWindow:
        return l.scanTitleOutsideWindow;
      case ScanReasonCode.alreadyUsed:
        return l.scanTitleAlreadyUsed;
      case ScanReasonCode.ticketInvalidated:
        return l.scanTitleInvalidated;
      case ScanReasonCode.duplicateScan:
        return l.scanTitleDuplicate;
      default:
        return l.scanTitleUnknown;
    }
  }

  static String mapMessage(String? reasonCode, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (reasonCode) {
      case ScanReasonCode.noUser:
        return l.scanReasonNoUser;
      case ScanReasonCode.noTicket:
        return l.scanReasonNoTicket;
      case ScanReasonCode.wrongEvent:
        return l.scanReasonWrongEvent;
      case ScanReasonCode.wrongDay:
        return l.scanReasonWrongDay;
      case ScanReasonCode.outsideScanWindow:
        return l.scanReasonOutsideWindow;
      case ScanReasonCode.alreadyUsed:
        return l.scanReasonAlreadyUsed;
      case ScanReasonCode.ticketInvalidated:
        return l.scanReasonTicketInvalidated;
      case ScanReasonCode.duplicateScan:
        return l.scanReasonDuplicateScan;
      default:
        return l.scanReasonUnknown;
    }
  }

  /// True for no user/no ticket, where the cause is unknown: the sheet shows
  /// a "possible reasons" list instead of one reason.
  static bool showsPossibleReasons(String? reasonCode) {
    return reasonCode == ScanReasonCode.noUser ||
        reasonCode == ScanReasonCode.noTicket;
  }
}
