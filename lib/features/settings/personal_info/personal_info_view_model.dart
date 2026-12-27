import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/country_codes.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/user/update_profile_request.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Personal info: profile labels, field updates (one shared PATCH helper)
/// and the avatar pick, crop, circular clip and upload flow.
class PersonalInfoViewModel extends ChangeNotifier {
  final UserProvider _userProvider;
  final ProfileRepository _controller = ProfileRepository.instance;

  bool _isLoading = false;
  bool _isUploadingAvatar = false;
  String? _error;
  String? _avatarError;

  bool get isLoading => _isLoading;
  bool get isUploadingAvatar => _isUploadingAvatar;
  String? get error => _error;
  String? get avatarError => _avatarError;

  /// Local preview bytes from UserProvider; non-null while uploading.
  Uint8List? get localAvatarBytes => _userProvider.pendingAvatarBytes;

  /// Network URL committed to the profile.
  String? get avatarUrl => _userProvider.user?.avatar;

  /// True when the user currently has an avatar set.
  bool get hasAvatar =>
      _userProvider.user?.avatar != null &&
      _userProvider.user!.avatar!.isNotEmpty;

  PersonalInfoViewModel({required UserProvider userProvider})
    : _userProvider = userProvider;

  // Read-only getters
  String get username => _userProvider.user?.username ?? '';
  String get email => _userProvider.user?.email ?? '';
  String get phone => _userProvider.user?.phone ?? '';
  String get displayName => _userProvider.user?.displayName ?? '';
  String get firstName => _userProvider.user?.firstName ?? '';
  String get lastName => _userProvider.user?.lastName ?? '';
  String get gender => _userProvider.user?.gender ?? '';
  String get dateOfBirth => _userProvider.user?.dateOfBirth ?? '';
  String get address => _userProvider.user?.address ?? '';
  String get city => _userProvider.user?.city ?? '';
  String get country => _userProvider.user?.country ?? '';

  // Display helpers
  String displayOr(String? value) =>
      (value == null || value.trim().isEmpty) ? '———' : value;

  String get displayNameLabel => displayOr(_userProvider.user?.displayName);
  String get firstNameLabel => displayOr(_userProvider.user?.firstName);
  String get lastNameLabel => displayOr(_userProvider.user?.lastName);
  String get genderLabel {
    final value = _userProvider.user?.gender;
    if (value == null || value.trim().isEmpty) return '———';
    final lower = value.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  String get dateOfBirthLabel {
    final raw = _userProvider.user?.dateOfBirth;
    if (raw == null || raw.trim().isEmpty) return '———';
    try {
      return raw.substring(0, 10);
    } catch (_) {
      return raw;
    }
  }

  DateTime? get dateOfBirthAsDateTime {
    final raw = _userProvider.user?.dateOfBirth;
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return DateTime.parse(raw);
    } catch (_) {
      return null;
    }
  }

  String get addressLabel => displayOr(_userProvider.user?.address);
  String get cityLabel => displayOr(_userProvider.user?.city);

  /// Country name for the stored ISO alpha-2 code ('EG' → 'Egypt'); the raw
  /// code when unknown.
  String get countryLabel {
    final code = _userProvider.user?.country;
    if (code == null || code.trim().isEmpty) return '———';
    final name = CountryCodes.toDisplayName(code);
    return name.isNotEmpty ? name : code;
  }

  String get phoneLabel => displayOr(_userProvider.user?.phone);

  /// Avatar from the gallery: pick, circle crop, circular PNG clip, instant
  /// preview (UserProvider), upload, PATCH /me, then clear the preview.
  Future<void> pickAndUploadAvatar(BuildContext context) async {
    final picker = ImagePicker();
    XFile? picked;
    try {
      picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
        requestFullMetadata: false,
      );
    } catch (_) {
      return;
    }
    if (picked == null) return;
    await _cropAndUpload(picked, context);
  }

  /// Same flow from the camera (the photo sheet's Take Photo).
  Future<void> pickFromCamera(BuildContext context) async {
    final picker = ImagePicker();
    XFile? picked;
    try {
      picked = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
        requestFullMetadata: false,
      );
    } catch (_) {
      return;
    }
    if (picked == null) return;
    await _cropAndUpload(picked, context);
  }

  /// Crop, circular clip, upload and PATCH, shared by gallery and camera.
  /// Bug: a failed upload does not clear the preview bytes.
  Future<void> _cropAndUpload(XFile picked, BuildContext context) async {
    if (!context.mounted) return;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final primary = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => theme.colorScheme.primary);
    final bgColor = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => AppColors.darkBg,
    );
    final fgColor = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => AppColors.darkText,
    );

    CroppedFile? cropped;
    try {
      cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: l10n.avatarCropTitle,
            toolbarColor: bgColor,
            toolbarWidgetColor: fgColor,
            backgroundColor: bgColor,
            activeControlsWidgetColor: primary,
            cropStyle: CropStyle.circle,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            hideBottomControls: false,
            showCropGrid: false,
          ),
          IOSUiSettings(
            title: l10n.avatarCropTitle,
            cancelButtonTitle: l10n.commonCancel,
            doneButtonTitle: l10n.avatarCropUsePhoto,
            cropStyle: CropStyle.circle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
            rotateButtonsHidden: false,
          ),
        ],
      );
    } catch (e) {
      _avatarError = e.toString();
      notifyListeners();
      return;
    }
    if (cropped == null) return;

    final String circularPath;
    final Uint8List circularBytes;
    try {
      final result = await _applyCircularClip(cropped.path);
      circularPath = result.path;
      circularBytes = result.bytes;
    } catch (e) {
      _avatarError = e.toString();
      notifyListeners();
      return;
    }

    _userProvider.setPendingAvatarBytes(circularBytes);
    _isUploadingAvatar = true;
    _avatarError = null;
    notifyListeners();

    try {
      final upload = await _controller.uploadAvatar(circularPath);
      await _update(UpdateProfileRequest(avatar: upload.key), field: 'avatar');
    } on DioException catch (e) {
      if (context.mounted) {
        _avatarError = _mapAvatarError(e, context);
      }
      _isUploadingAvatar = false;
      notifyListeners();
      return;
    } catch (_) {
      if (context.mounted) {
        _avatarError = AppLocalizations.of(context)!.errorGeneral;
      }
      _isUploadingAvatar = false;
      notifyListeners();
      return;
    }

    _userProvider.clearPendingAvatarBytes();
    _isUploadingAvatar = false;
    notifyListeners();
  }

  /// Removes the avatar (PATCH /me with avatar: '').
  Future<void> removeAvatar() async {
    _isUploadingAvatar = true;
    _avatarError = null;
    notifyListeners();
    try {
      await _update(UpdateProfileRequest(avatar: ''), field: 'avatar_removed');
      _userProvider.clearPendingAvatarBytes();
      _userProvider.clearAvatar();
    } catch (_) {
      // No context for a message: avatarError stays null
    }
    _isUploadingAvatar = false;
    notifyListeners();
  }

  /// Localized upload/PATCH error: AppErrorMapper for the AppError that
  /// ErrorInterceptor wraps in the DioException, else errorGeneral.
  String _mapAvatarError(DioException e, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final inner = e.error;
    if (inner is AppError) {
      return AppErrorMapper.map(inner, context);
    }
    return l.errorGeneral;
  }

  /// Clips [sourcePath] to a circle on a transparent background; returns the
  /// saved PNG path and its bytes (no second read).
  Future<({String path, Uint8List bytes})> _applyCircularClip(
    String sourcePath,
  ) async {
    final raw = await File(sourcePath).readAsBytes();
    final codec = await ui.instantiateImageCodec(raw);
    final frame = await codec.getNextFrame();
    final src = frame.image;

    final size = src.width < src.height ? src.width : src.height;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Circular clip path
    canvas.clipPath(
      Path()..addOval(Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble())),
    );

    // Draw image centred inside the square
    canvas.drawImageRect(
      src,
      Rect.fromLTWH(
        ((src.width - size) / 2).toDouble(),
        ((src.height - size) / 2).toDouble(),
        size.toDouble(),
        size.toDouble(),
      ),
      Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
      Paint(),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(size, size);
    final pngData = await img.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = pngData!.buffer.asUint8List();

    final dir = await getTemporaryDirectory();
    final outPath =
        '${dir.path}/avatar_circle_${DateTime.now().millisecondsSinceEpoch}.png';
    await File(outPath).writeAsBytes(pngBytes);

    return (path: outPath, bytes: pngBytes);
  }

  // Update helpers
  Future<bool> updateDisplayName(String value) =>
      _update(UpdateProfileRequest(displayName: value), field: 'display_name');
  Future<bool> updateFirstName(String value) =>
      _update(UpdateProfileRequest(firstName: value), field: 'first_name');
  Future<bool> updateLastName(String value) =>
      _update(UpdateProfileRequest(lastName: value), field: 'last_name');
  Future<bool> updateGender(String value) =>
      _update(UpdateProfileRequest(gender: value), field: 'gender');
  Future<bool> updateDateOfBirth(String value) =>
      _update(UpdateProfileRequest(dateOfBirth: value), field: 'date_of_birth');
  Future<bool> updateAddress(String value) =>
      _update(UpdateProfileRequest(address: value), field: 'address');
  Future<bool> updateCountry(String value) =>
      _update(UpdateProfileRequest(country: value), field: 'country');
  Future<bool> updateCity(String value) =>
      _update(UpdateProfileRequest(city: value), field: 'city');
  Future<bool> updateCountryAndCity(String country, String city) => _update(
    UpdateProfileRequest(country: country, city: city),
    field: 'country_city',
  );

  /// First and last name both set (the order requirement). Keep in sync with
  /// CartViewModel.ensureProfileComplete() for fwz_profile_completed.
  bool get _isProfileComplete {
    final user = _userProvider.user;
    final hasFirst = user?.firstName?.trim().isNotEmpty ?? false;
    final hasLast = user?.lastName?.trim().isNotEmpty ?? false;
    return hasFirst && hasLast;
  }

  Future<bool> _update(
    UpdateProfileRequest request, {
    required String field,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    // Before the write, to catch the incomplete → complete change
    final wasComplete = _isProfileComplete;
    try {
      final updated = await _controller.updateProfile(request);
      await _userProvider.setUser(updated);
      AnalyticsService.logProfileUpdated(field: field);
      // Only on the transition, not on later edits
      if (!wasComplete && _isProfileComplete) {
        MetaEventsService.logProfileCompleted();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, st) {
      AppLogger().error('[PersonalInfoViewModel] _update failed', e, st);
      _error = appL10n().profileUpdateError;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
