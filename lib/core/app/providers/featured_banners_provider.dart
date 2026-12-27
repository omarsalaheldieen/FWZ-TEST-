import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/banner/banner_model.dart';
import 'package:fwz/data/repositories/banner_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Global banners of the events home hero (`GET /banners`, public, not
/// event-scoped; the event page uses BannerProvider).
class FeaturedBannersProvider extends ChangeNotifier {
  FeaturedBannersProvider._();
  static final FeaturedBannersProvider instance = FeaturedBannersProvider._();

  final BannerRepository _repo = BannerRepository.instance;

  List<BannerModel> _banners = const [];
  List<BannerModel> get banners => _banners;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _loaded = false;
  bool get hasData => _loaded;

  bool _failed = false;
  bool get hasError => _failed && !_isLoading;

  /// Drops responses that belong to an older request.
  int _generation = 0;

  /// Language the shown banners were loaded in.
  final ShownFor _shown = ShownFor();

  /// No-op if loaded or loading.
  Future<void> load() async {
    if (_loaded || _isLoading) return;
    return _fetch();
  }

  /// Respects the cache's fresh window (no request inside it).
  Future<void> reload() => _fetch();

  /// Pull-to-refresh: always the network.
  Future<void> refresh() => _fetch(force: true);

  Future<void> _fetch({bool force = false}) async {
    final generation = ++_generation;
    bool isCurrent() => generation == _generation;
    final shown = _banners.isNotEmpty && _shown.matches();
    _isLoading = !shown;
    notifyListeners();
    await loadCacheFirst<List<BannerModel>>(
      peek: _repo.peekBanners,
      fetch: (force) => _repo.getBanners(force: force),
      hasData: shown,
      isCurrent: isCurrent,
      force: force,
      apply: (banners, {required fromCache}) {
        _banners = List.unmodifiable(banners);
        _shown.mark();
        _failed = false;
        _loaded = true;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e, st, {required hadData}) {
        AppLogger().error('[FeaturedBannersProvider] load failed', e, st);
        // Fail-open: the hero just hides; the last good banners stay.
        _failed = !hadData;
      },
    );
    if (!isCurrent()) return;
    _loaded = true;
    _isLoading = false;
    notifyListeners();
  }
}
