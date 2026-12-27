import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/common/layout/event_empty_state.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/quest/quest_model.dart';
import 'package:fwz/features/quests/view/widgets/quest_card.dart';
import 'package:fwz/features/quests/view/widgets/quest_card_shimmer.dart';
import 'package:fwz/features/quests/view/widgets/quest_description_sheet.dart';
import 'package:fwz/features/quests/view/widgets/quests_style.dart';
import 'package:fwz/features/quests/view/widgets/quests_toggle.dart';
import 'package:fwz/features/quests/view_model/quests_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Quests list: title, search (local title filter), All/Finished toggle
/// and quest cards on the event theme; both tabs come from one fetch.
class QuestsPage extends StatefulWidget {
  const QuestsPage({super.key});

  @override
  State<QuestsPage> createState() => _QuestsPageState();
}

class _QuestsPageState extends State<QuestsPage> {
  late final QuestsViewModel _vm;
  late final TextEditingController _searchController;
  QuestsTab _tab = QuestsTab.all;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _vm = QuestsViewModel();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _vm.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: _QuestsView(
        tab: _tab,
        onTabSelected: (t) => setState(() => _tab = t),
        searchController: _searchController,
        query: _query,
        onQueryChanged: (q) => setState(() => _query = q),
      ),
    );
  }
}

class _QuestsView extends StatelessWidget {
  final QuestsTab tab;
  final ValueChanged<QuestsTab> onTabSelected;
  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onQueryChanged;

  const _QuestsView({
    required this.tab,
    required this.onTabSelected,
    required this.searchController,
    required this.query,
    required this.onQueryChanged,
  });

  List<QuestModel> _filtered(List<QuestModel> source) {
    if (query.trim().isEmpty) return source;
    final q = query.trim().toLowerCase();
    return source
        .where((quest) => quest.title.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final vm = context.watch<QuestsViewModel>();
    // Watched so QuestCard's check-in gate rebuilds when a check-in lands
    context.watch<UserTicketsProvider>();
    final unfiltered = tab == QuestsTab.all ? vm.all : vm.finished;
    final visible = _filtered(unfiltered);
    final isSearching = query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: p.bgCanvas,
      // Tapping empty space dismisses the keyboard
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: AppSafeArea(
          child: Column(
            // start pins the subtitle left (the default centers it)
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: back, then title + subtitle
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 34.r,
                    height: 34.r,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: context.eventRadii.full,
                      border: Border.all(color: p.borderStrong, width: 1.5),
                    ),
                    child: PhosphorIcon(
                      rtl
                          ? PhosphorIconsBold.arrowRight
                          : PhosphorIconsBold.arrowLeft,
                      size: 18.r,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: Text(
                  l10n.questsPageTitle.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: questsHeadline(context, size: 28),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Text(
                  l10n.questsPageSubtitle,
                  style: context.eventText
                      .style(EventTextKind.bodySm)
                      .copyWith(color: p.textSecondary),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: _SearchField(
                  controller: searchController,
                  onChanged: onQueryChanged,
                  hint: l10n.questsSearchHint,
                ),
              ),
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: QuestsToggle(
                  selected: tab,
                  onChanged: onTabSelected,
                  allLabel: l10n.questsTabAll,
                  finishedLabel: l10n.questsTabFinished,
                ),
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: FwzRefreshWrapper(
                  onRefresh: vm.reload,
                  child: vm.isLoading
                      ? ListView.separated(
                          physics: const ClampingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                          itemCount: 5,
                          separatorBuilder: (_, _) => SizedBox(height: 12.h),
                          // Card-shaped skeleton on first load only;
                          // pull-to-refresh keeps the data visible.
                          itemBuilder: (_, _) => const QuestCardShimmer(),
                        )
                      : vm.hasError
                      ? _ErrorState(
                          message: vm.errorMessage,
                          onRetry: vm.reload,
                        )
                      : visible.isEmpty
                      ? _EmptyState(tab: tab, isSearching: isSearching)
                      : ListView.separated(
                          physics: const ClampingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => SizedBox(height: 12.h),
                          itemBuilder: (_, index) {
                            final quest = visible[index];
                            return QuestCard(
                              quest: quest,
                              onTap: () => showQuestDescriptionSheet(
                                context,
                                quest: quest,
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Search field.
class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;

  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.md,
        border: Border.all(color: p.borderDefault),
      ),
      child: Row(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.magnifyingGlass,
            size: 20.r,
            color: p.textTertiary,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: p.actionPrimaryBg,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: p.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: context.eventText
                    .style(EventTextKind.bodyLgMedium)
                    .copyWith(color: p.textTertiary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String? message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;

    return ListView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 80.h, 24.w, 24.h),
      children: [
        PhosphorIcon(
          PhosphorIconsRegular.warningCircle,
          size: 56.r,
          color: p.statusDangerFg,
        ),
        SizedBox(height: 16.h),
        Text(
          message ?? l10n.questsLoadError,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.bodyMd)
              .copyWith(color: p.textSecondary),
        ),
        SizedBox(height: 24.h),
        Center(
          child: CustomButton(
            text: l10n.activationsRetry,
            onPressed: onRetry,
            shrinkWrap: true,
            height: 44,
            buttonColor: p.actionPrimaryBg,
            textColor: p.textOnPrimary,
            padding: EdgeInsets.symmetric(horizontal: 28.w),
          ),
        ),
      ],
    );
  }
}

/// Empty list: no quests, none finished, or no search match.
class _EmptyState extends StatelessWidget {
  final QuestsTab tab;
  final bool isSearching;

  const _EmptyState({required this.tab, required this.isSearching});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, title, body) = isSearching
        ? (PhosphorIconsRegular.magnifyingGlass, l10n.questsSearchEmpty, null)
        : tab == QuestsTab.all
        ? (
            PhosphorIconsRegular.question,
            l10n.questsEmpty,
            l10n.questsEmptyBody,
          )
        : (
            PhosphorIconsRegular.sealCheck,
            l10n.questsEmptyFinished,
            l10n.questsEmptyFinishedBody,
          );

    return EventEmptyStateList(
      child: EventEmptyState(icon: icon, title: title, body: body),
    );
  }
}
