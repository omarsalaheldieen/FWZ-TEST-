import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/feature_scan/feature_scan_result_model.dart';
import 'package:fwz/data/models/feature_scan/ticket_feature_definition_model.dart';
import 'package:fwz/data/models/ticket/ticket_feature_model.dart';
import 'package:fwz/data/repositories/feature_scan_repository.dart';
import 'package:material_ui/material_ui.dart';

/// A scan's server result (success or reason code, both HTTP 200) or a
/// request failure.
class FeatureScanFeedback {
  final FeatureScanResultModel? result;
  final bool isRequestError;

  const FeatureScanFeedback.result(FeatureScanResultModel this.result)
    : isRequestError = false;

  const FeatureScanFeedback.requestError()
    : result = null,
      isRequestError = true;

  bool get isSuccess => result?.isSuccessful ?? false;
}

/// Feature scan state: the staff event's SCAN features (auto-selected when
/// only one) plus scan submission against the selected feature. The server
/// picks the event day.
class FeatureScanViewModel extends ChangeNotifier {
  final FeatureScanRepository _repository = FeatureScanRepository.instance;

  bool _isLoadingFeatures = true;
  bool get isLoadingFeatures => _isLoadingFeatures;

  /// A real load failure (not just zero SCAN features).
  bool _hasLoadError = false;
  bool get hasLoadError => _hasLoadError;

  List<TicketFeatureDefinitionModel> _features = const [];
  List<TicketFeatureDefinitionModel> get features => _features;

  bool get hasNoScannableFeatures =>
      !_isLoadingFeatures && !_hasLoadError && _features.isEmpty;

  String? _selectedFeatureId;
  String? get selectedFeatureId => _selectedFeatureId;

  TicketFeatureDefinitionModel? get selectedFeature {
    final id = _selectedFeatureId;
    if (id == null) return null;
    for (final f in _features) {
      if (f.id == id) return f;
    }
    return null;
  }

  FeatureScanViewModel({required String eventId}) {
    _loadFeatures(eventId);
  }

  Future<void> _loadFeatures(String eventId) async {
    try {
      final all = await _repository.getTicketFeatures(eventId: eventId);
      // Only SCAN features are staff-scannable (CODE is self-revealed).
      _features = all
          .where((f) => f.type == TicketFeatureType.scan && f.isActive)
          .toList();
      if (_features.length == 1) _selectedFeatureId = _features.first.id;
      _isLoadingFeatures = false;
    } catch (e, st) {
      AppLogger().error('[FeatureScanViewModel] load features failed', e, st);
      _hasLoadError = true;
      _isLoadingFeatures = false;
    }
    notifyListeners();
  }

  /// Called by the feature-selector chips. No-op if unchanged.
  void setFeature(String id) {
    if (_selectedFeatureId == id) return;
    _selectedFeatureId = id;
    // A different feature means any in-progress scan feedback is stale.
    _feedback = null;
    notifyListeners();
  }

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  FeatureScanFeedback? _feedback;
  FeatureScanFeedback? get feedback => _feedback;

  /// A result sheet is showing (pauses re-submission).
  bool get isShowingFeedback => _feedback != null;

  void logScanOpened() => AnalyticsService.logFeatureScanOpened();

  /// Scans [qrCode] against the selected feature; one request at a time.
  Future<void> submit(String qrCode) async {
    if (_isSubmitting || isShowingFeedback) return;
    final featureId = _selectedFeatureId;
    if (featureId == null || qrCode.trim().isEmpty) return;

    _isSubmitting = true;
    notifyListeners();

    try {
      final result = await _repository.scan(
        qrCode: qrCode.trim(),
        featureId: featureId,
      );
      _feedback = FeatureScanFeedback.result(result);
      if (result.isSuccessful) {
        AnalyticsService.logFeatureScanSuccess();
      } else {
        AnalyticsService.logFeatureScanFailed(
          reason: result.reasonCode ?? 'unknown',
        );
      }
    } catch (_) {
      _feedback = const FeatureScanFeedback.requestError();
      AnalyticsService.logFeatureScanFailed(reason: 'request_error');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Called after the result sheet is dismissed — clears feedback so the
  /// camera can resume scanning for the next attendee.
  void resetForNextScan() {
    _feedback = null;
    notifyListeners();
  }
}
