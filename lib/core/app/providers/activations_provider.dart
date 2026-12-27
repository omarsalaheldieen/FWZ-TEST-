import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/mixins/event_catalog_load.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/data/repositories/activation_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Public activation catalog of the selected event (guests included).
class ActivationsProvider extends ChangeNotifier
    with EventCatalogLoad<List<ActivationModel>> {
  ActivationsProvider._();
  static final ActivationsProvider instance = ActivationsProvider._();

  // Data
  final List<ActivationModel> _activations = [];

  List<ActivationModel> get activations => List.unmodifiable(_activations);

  List<ActivationModel> get featuredActivations =>
      List.unmodifiable(_activations.where((a) => a.isFeatured));

  final ActivationRepository _ctrl = ActivationRepository.instance;

  /// Not cached; the detail call returns fields the list may omit.
  Future<ActivationModel> fetchDetail(String id) => _ctrl.getActivationById(id);

  // Catalog load
  @override
  String get catalogTag => '[ActivationsProvider]';

  @override
  String get catalogErrorMessage => appL10n().activationsLoadError;

  @override
  Future<Cached<List<ActivationModel>>?> peekCatalog(String eventId) =>
      _ctrl.peekActivations(eventId: eventId);

  @override
  Cached<List<ActivationModel>>? peekCatalogSync(String eventId) =>
      _ctrl.peekActivationsSync(eventId: eventId);

  @override
  Future<List<ActivationModel>> fetchCatalog(
    String eventId, {
    required bool force,
  }) => _ctrl.getActivations(eventId: eventId, force: force);

  @override
  void applyCatalog(List<ActivationModel> data) => _activations
    ..clear()
    ..addAll(data);

  @override
  void clearCatalog() => _activations.clear();
}
