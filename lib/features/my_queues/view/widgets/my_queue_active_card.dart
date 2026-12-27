import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/features/my_queues/view/widgets/queue_status_gradient_card.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Active-section card for a PLAYING participation (blue gradient card).
class MyQueueActiveCard extends StatelessWidget {
  final ParticipationModel participation;

  const MyQueueActiveCard({super.key, required this.participation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return QueueStatusGradientCard(
      thumbnailUrl: participation.activationThumbnail,
      title: participation.activationName ?? '',
      subtitle: l10n.myQueuesQueueNumber('${participation.queueNumber ?? '-'}'),
      badgeIcon: PhosphorIconsFill.gameController,
      badgeLabel: l10n.activationsStatusPlaying,
      anchorColor: context.eventColors.bgSurface,
      brightColor: context.eventColors.bgSurface,
      borderColor: context.eventColors.actionPrimaryBorder,
      badgeTextColor: context.eventColors.statusInfoFg,
      badgeBackgroundColor: context.eventColors.statusInfoBg,
      badgeBorderColor: context.eventColors.statusInfoBorder,
      footer: QueueGradientInfoNote(
        anchorColor: context.eventColors.statusInfoBg,
        accentColor: context.eventColors.statusInfoFg,
        borderColor: context.eventColors.statusInfoBorder,
        message: l10n.myQueuesResultsNote,
      ),
    );
  }
}
