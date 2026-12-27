import 'package:flutter/widgets.dart' show IconData;

/// Display data for one staff job card. StaffHomeViewModel builds the list
/// (permission gating) and handles taps.
class StaffAction {
  /// Permission key that gates this action (permission_keys.dart); also the
  /// analytics `action` value.
  final String requiredPermission;

  /// Localized title shown in the job card.
  final String title;

  /// Localized one-line subtitle shown under the title.
  final String subtitle;

  /// Icon shown in the card's leading badge.
  final IconData icon;

  /// Route pushed on tap (StaffHomeViewModel.onJobTap navigates).
  final String route;

  const StaffAction({
    required this.requiredPermission,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });
}
