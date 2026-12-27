import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/avatar_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/screen_brightness_service.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';
import 'package:fwz/features/home/model/home_model.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_ticket_detail_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:provider/provider.dart';

/// QR sheet of the open event: the user's QR code plus today's ticket
/// with scan buttons, or "Get Ticket Now".
class QrBottomSheet extends StatefulWidget {
  final HomeModel model;

  const QrBottomSheet({super.key, required this.model});

  @override
  State<QrBottomSheet> createState() => _QrBottomSheetState();
}

class _QrBottomSheetState extends State<QrBottomSheet> {
  @override
  void initState() {
    super.initState();
    // Scanners read a bright screen faster
    unawaited(ScreenBrightnessService.maximize());
    // No-op once this event's tickets are loaded or loading.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UserTicketsProvider>().load();
    });
  }

  @override
  void dispose() {
    unawaited(ScreenBrightnessService.restore());
    super.dispose();
  }

  /// Closes the sheet and opens [route] over the event page.
  void _closeThenPush(String route) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsProvider>();
    final scanButtons = <Widget>[
      if (settings.rafflesEnabled)
        _FilledScanButton(
          label: l10n.raffleScanCta,
          onTap: () => _closeThenPush(AppRoutes.raffleScan),
        ),
      if (settings.questsEnabled)
        _FilledScanButton(
          label: l10n.qrSheetScanQuest,
          // A quest scan needs the quest's id, so this opens the Quests
          // list, where each quest has its own Scan.
          onTap: () => _closeThenPush(AppRoutes.quests),
        ),
    ];
    final model = widget.model;
    final userTickets = context.watch<UserTicketsProvider>();
    final isLoadingTicket = !userTickets.hasData;
    final featuredTicket = userTickets.featuredTicket;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          left: 32.w,
          right: 32.w,
          top: 12.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 32.h,
        ),
        decoration: BoxDecoration(
          color: context.eventColors.bgCanvas,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            SizedBox(
              height: 28.r,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: context.eventColors.bgSurfaceRaised,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Avatar, name and username
            Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.eventColors.textTertiary, width: 2),
              ),
              child: ClipOval(
                child: AvatarImage(size: 84.r, iconSize: 36.r),
              ),
            ),

            Text(
              model.displayName,
              textAlign: TextAlign.center,
              style: context.eventText.style(EventTextKind.titleLg).copyWith(color: context.eventColors.textPrimary),
            ),

            if (model.username.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(
                '@${model.username}',
                textAlign: TextAlign.center,
                style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
              ),
            ],

            SizedBox(height: 15.h),

            // QR code, shown immediately (not tied to the ticket fetch)
            _QrCodeViewfinder(qrCode: model.qrCode),

            SizedBox(height: 15.h),

            Text(
              l10n.yourQrCode,
              textAlign: TextAlign.center,
              style: context.eventText.style(EventTextKind.bodyLgMedium).copyWith(color: context.eventColors.textTertiary),
            ),

            SizedBox(height: 24.h),

            // Scan buttons, only once a ticket has loaded, and only for the
            // modules this event has enabled (feature.*.enabled)
            if (!isLoadingTicket &&
                featuredTicket != null &&
                scanButtons.isNotEmpty) ...[
              Row(
                children: [
                  for (var i = 0; i < scanButtons.length; i++) ...[
                    if (i > 0) SizedBox(width: 24.w),
                    Expanded(child: scanButtons[i]),
                  ],
                ],
              ),
              SizedBox(height: 24.h),
            ],

            // Featured ticket card, else "Get Ticket Now"
            if (isLoadingTicket) ...[
              ShimmerBox(
                width: double.infinity,
                height: 108,
                borderRadius: context.eventRadius.xl,
              ),
            ] else if (featuredTicket != null) ...[
              _QrTicketCard(ticket: featuredTicket),
            ] else ...[
              _FilledActionButton(
                label: l10n.qrSheetGetTicketNow,
                onTap: () => _closeThenPush(AppRoutes.tickets),
              ),
            ],

            SizedBox(height: 16.h),
            SizedBox(height: AppSafeArea.bottomInset(context)),
          ],
        ),
      ),
    );
  }
}

// QR code inside rounded corner brackets
class _QrCodeViewfinder extends StatelessWidget {
  final String qrCode;

  const _QrCodeViewfinder({required this.qrCode});

  @override
  Widget build(BuildContext context) {
    final qrColor = context.eventColors.textPrimary;
    return SizedBox(
      width: 210.r,
      height: 210.r,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: QrCornerBracketsPainter(
                color: context.eventColors.actionPrimaryBg,
                strokeWidth: 3.r,
                cornerRadius: 12.r,
                armLength: 36.r,
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(24.r),
              child: qrCode.isNotEmpty
                  ? PrettyQrView.data(
                      data: qrCode,
                      decoration: PrettyQrDecoration(
                        shape: PrettyQrSmoothSymbol(color: qrColor),
                      ),
                    )
                  : Center(
                      child: Icon(Icons.qr_code_2, size: 80.r, color: qrColor),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Four rounded corner brackets: an arm, the corner arc, then an arm along
/// the next edge, all wound clockwise.
class QrCornerBracketsPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double cornerRadius;
  final double armLength;

  const QrCornerBracketsPainter({
    required this.color,
    required this.strokeWidth,
    required this.cornerRadius,
    required this.armLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;
    final r = cornerRadius;
    final a = armLength;
    final radius = Radius.circular(r);

    // Top-left: arm up the left edge → arc → arm along the top edge.
    canvas.drawPath(
      Path()
        ..moveTo(0, r + a)
        ..lineTo(0, r)
        ..arcToPoint(Offset(r, 0), radius: radius, clockwise: true)
        ..lineTo(r + a, 0),
      paint,
    );

    // Top-right: arm along the top edge → arc → arm down the right edge.
    canvas.drawPath(
      Path()
        ..moveTo(w - r - a, 0)
        ..lineTo(w - r, 0)
        ..arcToPoint(Offset(w, r), radius: radius, clockwise: true)
        ..lineTo(w, r + a),
      paint,
    );

    // Bottom-right: arm up the right edge → arc → arm along the bottom edge.
    canvas.drawPath(
      Path()
        ..moveTo(w, h - r - a)
        ..lineTo(w, h - r)
        ..arcToPoint(Offset(w - r, h), radius: radius, clockwise: true)
        ..lineTo(w - r - a, h),
      paint,
    );

    // Bottom-left: arm along the bottom edge → arc → arm up the left edge.
    canvas.drawPath(
      Path()
        ..moveTo(r + a, h)
        ..lineTo(r, h)
        ..arcToPoint(Offset(0, h - r), radius: radius, clockwise: true)
        ..lineTo(0, h - r - a),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant QrCornerBracketsPainter oldDelegate) =>
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth ||
      cornerRadius != oldDelegate.cornerRadius ||
      armLength != oldDelegate.armLength;
}

// Featured ticket: tier, ticket name and a link to its detail sheet
class _QrTicketCard extends StatelessWidget {
  final UserTicketModel ticket;
  const _QrTicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final info = ticket.ticket;
    // Headline is the ticket's own name; the event-day title is a fallback.
    final headline = info.title.isNotEmpty ? info.title : info.eventDay.title;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        border: Border.all(
          color: context.eventColors.actionPrimaryBg.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: context.eventRadii.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                PhosphorIconsFill.ticket,
                size: 14.r,
                color: info.ticketType.color,
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  info.ticketType.title,
                  style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: context.eventText.style(EventTextKind.titleLg).copyWith(color: context.eventColors.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 12.h),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => MyTicketDetailSheet.show(
              context,
              ticketId: info.id,
              userTicketId: ticket.id,
              isTransferable: ticket.status == UserTicketStatus.confirmed,
              isSwitched: ticket.isSwitched,
              isGifted: ticket.isGifted,
            ),
            child: Text(
              l10n.qrSheetViewTicketFeature,
              style: context.eventText.style(EventTextKind.badge).copyWith(color: context.eventColors.actionPrimaryBg),
            ),
          ),
        ],
      ),
    );
  }
}

// "Get Ticket Now" button (no-ticket state)
class _FilledActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FilledActionButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.eventColors.actionPrimaryBg,
          borderRadius: context.eventRadii.md,
        ),
        child: Text(
          label,
          style: context.eventText.style(EventTextKind.bodyLgMedium).copyWith(color: context.eventColors.textOnPrimary),
        ),
      ),
    );
  }
}

// "Scan Raffle" / "Scan Quest" button with a leading scan icon
class _FilledScanButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FilledScanButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.eventColors.actionPrimaryBg,
          borderRadius: context.eventRadii.md,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsFill.scan,
              size: 24.r,
              color: context.eventColors.textOnPrimary,
            ),
            SizedBox(width: 12.w),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.eventText.style(EventTextKind.bodyLgMedium).copyWith(color: context.eventColors.textOnPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
