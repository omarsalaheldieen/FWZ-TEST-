import 'package:dio/dio.dart';
import 'package:fwz/common/sheets/confirm_action_sheet.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Account deletion for the confirm sheet, with reauth on 403.
class DeleteAccountViewModel extends ChangeNotifier {
  final AppStateProvider _appState;
  final ProfileRepository _controller = ProfileRepository.instance;

  DeleteAccountViewModel({required AppStateProvider appState})
    : _appState = appState;

  /// DELETE /me then sign out. On reauth-required, pushes /reauth and
  /// retries; other errors throw SheetError for the sheet.
  Future<void> confirmDelete(BuildContext context) async {
    try {
      await _controller.deleteAccount();
      // Before signOut clears the user ID
      await AnalyticsService.logAccountDeleted();
      await _appState.signOut();
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError &&
          inner.code == AppErrorCode.forbiddenReauthRequired) {
        // Reauth on top; the sheet stays underneath
        if (!context.mounted) return;
        final authed = await context.push<bool>(AppRoutes.reauth);
        if (authed == true && context.mounted) {
          // Confirmed: retry
          await confirmDelete(context);
        }
        // Cancelled: the sheet stays open with no error
      } else {
        final appError = inner is AppError
            ? AppError(code: inner.code, details: inner.details)
            : AppError(code: AppErrorCode.unknown);
        // SheetError shows the message inside the sheet
        if (context.mounted) {
          throw SheetError(AppErrorMapper.map(appError, context));
        }
      }
    } catch (e) {
      if (e is SheetError) rethrow;
      if (context.mounted) {
        throw SheetError(
          AppErrorMapper.map(AppError(code: AppErrorCode.unknown), context),
        );
      }
    }
  }
}
