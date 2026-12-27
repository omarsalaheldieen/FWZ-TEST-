import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/user/session_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Session card: device, last active, an "Active" pill or Revoke, then a
/// details grid. The current device is outlined in success colour.
class DevicesSessionCard extends StatelessWidget {
  final SessionModel session;
  final bool isRevoking;
  final VoidCallback onRevoke;

  const DevicesSessionCard({
    super.key,
    required this.session,
    required this.isRevoking,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final isCurrent = session.isCurrent;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: BorderRadius.circular(appPanelRadius(context).r),
        border: Border.all(
          color: isCurrent
              ? context
                    .eventColorOr(
                      (p) => p.statusSuccessFg,
                      fwz: () => c.success,
                    )
                    .withValues(alpha: 0.7)
              : context.eventColorOr(
                  (p) => p.borderDefault,
                  fwz: () => c.panelBorder,
                ),
          width: isCurrent ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _DeviceIconTile(session: session),
              SizedBox(width: 12.w),
              Expanded(
                child: _DeviceInfo(session: session, l10n: l10n),
              ),
              SizedBox(width: 8.w),
              if (isCurrent)
                _ActiveBadge(label: l10n.devicesActiveLabel)
              else
                _RevokeButton(
                  isRevoking: isRevoking,
                  onRevoke: onRevoke,
                  label: l10n.devicesRevokeButton,
                ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Container(
              height: 1,
              color: context.eventColorOr(
                (p) => p.borderDefault,
                fwz: () => c.panelBorder,
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Detail(
                  label: l10n.devicesIpAddressLabel,
                  value: session.ipAddress,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _Detail(
                  label: l10n.devicesLastActivityLabel,
                  value: isCurrent
                      ? l10n.notifJustNow
                      : _relativeLastActive(session, l10n),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _Detail(
            label: l10n.devicesSessionStartedLabel,
            value: _formatFullDate(session.createdAt),
          ),
        ],
      ),
    );
  }
}

/// "5 minutes ago" style text for the last activity.
String _relativeLastActive(SessionModel session, AppLocalizations l10n) {
  try {
    final diff = DateTime.now().difference(
      DateTime.parse(session.lastActiveAt).toLocal(),
    );
    if (diff.inMinutes < 2) return l10n.devicesActiveNow;
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} ${l10n.devicesMinutesAgo}';
    }
    if (diff.inHours < 24) return '${diff.inHours} ${l10n.devicesHoursAgo}';
    return '${diff.inDays} ${l10n.devicesDaysAgo}';
  } catch (_) {
    return session.lastActiveAt;
  }
}

String _formatFullDate(String iso) {
  try {
    final dt = DateTime.parse(iso).toLocal();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${kMonthAbbreviations[dt.month - 1]} ${dt.day}, ${dt.year} · $hh:$mm';
  } catch (_) {
    return iso;
  }
}

/// Device-type icon: success-tinted for the current device, neutral chip
/// for the others.
class _DeviceIconTile extends StatelessWidget {
  final SessionModel session;

  const _DeviceIconTile({required this.session});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isCurrent = session.isCurrent;
    return Container(
      width: 44.r,
      height: 44.r,
      decoration: BoxDecoration(
        color: isCurrent
            ? context
                  .eventColorOr((p) => p.statusSuccessFg, fwz: () => c.success)
                  .withValues(alpha: 0.14)
            : context.eventColorOr((p) => p.stateHover, fwz: () => c.chip),
        borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
      ),
      child: Center(
        child: PhosphorIcon(
          _iconForDeviceType(),
          size: 22.r,
          color: isCurrent
              ? context.eventColorOr(
                  (p) => p.statusSuccessFg,
                  fwz: () => c.success,
                )
              : context.eventColorOr(
                  (p) => p.textSecondary,
                  fwz: () => c.inkMuted,
                ),
        ),
      ),
    );
  }

  IconData _iconForDeviceType() {
    if (session.isTablet) return PhosphorIconsRegular.deviceTabletCamera;
    if (session.isDesktop) return PhosphorIconsRegular.laptop;
    if (session.isWeb) return PhosphorIconsRegular.globeSimple;
    return PhosphorIconsRegular.deviceMobileCamera;
  }
}

/// Device name, then "Active now" (current) or "Last active: …".
class _DeviceInfo extends StatelessWidget {
  final SessionModel session;
  final AppLocalizations l10n;

  const _DeviceInfo({required this.session, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final isCurrent = session.isCurrent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          session.deviceName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.eventText
              .or(
                EventTextKind.labelLg,
                fwz: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => c.ink,
                  ),
                ),
              )
              ?.copyWith(
                color: context.eventColorOr(
                  (p) => p.textPrimary,
                  fwz: () => c.ink,
                ),
              ),
        ),
        SizedBox(height: 2.h),
        Text(
          isCurrent
              ? l10n.devicesActiveNow
              : '${l10n.devicesLastActiveLabel} ${_relativeLastActive(session, l10n)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.eventText
              .or(
                EventTextKind.bodySm,
                fwz: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                  color: isCurrent
                      ? context.eventColorOr(
                          (p) => p.statusSuccessFg,
                          fwz: () => c.success,
                        )
                      : context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => c.inkMuted,
                        ),
                ),
              )
              ?.copyWith(
                color: isCurrent
                    ? context.eventColorOr(
                        (p) => p.statusSuccessFg,
                        fwz: () => c.success,
                      )
                    : context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => c.inkMuted,
                      ),
              ),
        ),
      ],
    );
  }
}

/// Success-tinted pill with a check: the current device.
class _ActiveBadge extends StatelessWidget {
  final String label;

  const _ActiveBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: context
            .eventColorOr((p) => p.statusSuccessFg, fwz: () => c.success)
            .withValues(alpha: 0.14),
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
        border: Border.all(
          color: context
              .eventColorOr((p) => p.statusSuccessFg, fwz: () => c.success)
              .withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsBold.checkCircle,
            size: 12.r,
            color: context.eventColorOr(
              (p) => p.statusSuccessFg,
              fwz: () => c.success,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            label.toUpperCase(),
            style: context.eventText
                .or(
                  EventTextKind.badge,
                  fwz: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: isRtl ? 0 : 1,
                    height: 1.2,
                    color: context.eventColorOr(
                      (p) => p.statusSuccessFg,
                      fwz: () => c.success,
                    ),
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.statusSuccessFg,
                    fwz: () => c.success,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

/// Outlined Revoke pill (spinner while revoking): accent outline in an
/// event theme, light outline in FWZ.
class _RevokeButton extends StatelessWidget {
  final bool isRevoking;
  final VoidCallback onRevoke;
  final String label;

  const _RevokeButton({
    required this.isRevoking,
    required this.onRevoke,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final outline = c.isFwz
        ? context.eventColorOr((p) => p.borderStrong, fwz: () => c.borderStrong)
        : context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => c.accent);
    return GestureDetector(
      onTap: isRevoking ? null : onRevoke,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 32.r,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: outline),
          borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
        ),
        child: isRevoking
            ? SizedBox(
                width: 14.r,
                height: 14.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => c.ink,
                  ),
                ),
              )
            : Text(
                appButtonLabel(context, label),
                style: appButtonTextStyle(
                  context,
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => c.ink,
                  ),
                ),
              ),
      ),
    );
  }
}

/// Group-label key above its value.
class _Detail extends StatelessWidget {
  final String label;
  final String value;

  const _Detail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GroupLabel(label),
        SizedBox(height: 4.h),
        Text(
          value,
          style: context.eventText
              .or(
                EventTextKind.bodyMd,
                fwz: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => c.ink,
                  ),
                ),
              )
              ?.copyWith(
                color: context.eventColorOr(
                  (p) => p.textPrimary,
                  fwz: () => c.ink,
                ),
              ),
        ),
      ],
    );
  }
}

/// Uppercase tracked group label.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      label.toUpperCase(),
      style: context.eventText
          .or(
            EventTextKind.buttonSm,
            fwz: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: isRtl ? 0 : 1.5,
              height: 1.3,
              color: context.eventColorOr(
                (p) => p.textTertiary,
                fwz: () => context.appColors.hint,
              ),
            ),
          )
          ?.copyWith(
            color: context.eventColorOr(
              (p) => p.textTertiary,
              fwz: () => context.appColors.hint,
            ),
          ),
    );
  }
}
