import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/data/models/score/score_admin_user_list_model.dart';
import 'package:fwz/data/repositories/score_admin_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Paginated, searchable GET /users list for the Score Admin desk. Load
/// more appends; a search (on submit) replaces the list from page 1.
class ScoreAdminUsersViewModel extends ChangeNotifier {
  final ScoreAdminRepository _repository = ScoreAdminRepository.instance;

  static const int _pageSize = 20;

  List<ScoreAdminUserListItemModel> _users = [];
  List<ScoreAdminUserListItemModel> get users => _users;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  bool _hasNextPage = false;
  bool get hasNextPage => _hasNextPage;

  int _page = 1;
  String? _search;

  AppError? _loadError;
  AppError? get loadError => _loadError;

  ScoreAdminUsersViewModel() {
    loadInitial();
  }

  Future<void> loadInitial() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    await _fetch(page: 1, replace: true);
    _isLoading = false;
    notifyListeners();
  }

  /// Replaces the list with page 1 of the results; null or blank clears the
  /// filter.
  Future<void> search(String? query) async {
    final trimmed = query?.trim();
    _search = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    _isSearching = true;
    _loadError = null;
    notifyListeners();
    await _fetch(page: 1, replace: true);
    _isSearching = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || _isSearching || !_hasNextPage) return;
    _isLoadingMore = true;
    notifyListeners();
    await _fetch(page: _page + 1, replace: false);
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> _fetch({required int page, required bool replace}) async {
    try {
      final result = await _repository.fetchUsers(
        page: page,
        limit: _pageSize,
        search: _search,
      );
      _page = result.meta.page;
      _hasNextPage = result.meta.hasNextPage;
      _users = replace ? result.items : [..._users, ...result.items];
      _loadError = null;
    } on DioException catch (e) {
      _loadError = e.error is AppError
          ? e.error as AppError
          : AppError(code: AppErrorCode.unknown);
      if (replace) _users = [];
    } catch (_) {
      _loadError = AppError(code: AppErrorCode.unknown);
      if (replace) _users = [];
    }
  }
}
