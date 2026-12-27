import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/prize/prize_model.dart';
import 'package:fwz/features/prizes/model/prize_invalid_item_message.dart';
import 'package:fwz/features/prizes/view/confirmed_request_view.dart';
import 'package:fwz/features/prizes/view/widgets/prize_card.dart';
import 'package:fwz/features/prizes/view/widgets/prize_detail_sheet.dart';
import 'package:fwz/features/prizes/view/widgets/prize_selection_invalid_sheet.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_empty_state.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_invalid_items_alert.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_points_header.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_request_fab.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_shimmer.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/features/prizes/view_model/prizes_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Prizes tab content (no Scaffold or title). An active confirmed request
/// takes over the whole tab; otherwise search, points and the prize grid.
class PrizesView extends StatelessWidget {
  const PrizesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PrizesViewModel>(
      create: (ctx) => PrizesViewModel(provider: ctx.read<PrizesProvider>()),
      child: const _PrizesBody(),
    );
  }
}

class _PrizesBody extends StatefulWidget {
  const _PrizesBody();

  @override
  State<_PrizesBody> createState() => _PrizesBodyState();
}

class _PrizesBodyState extends State<_PrizesBody> {
  late final TextEditingController _searchController;

  /// Current VM, so [_onVmChanged] can move to a recreated instance.
  PrizesViewModel? _vm;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final vm = context.read<PrizesViewModel>();
    if (_vm != vm) {
      _vm?.removeListener(_onVmChanged);
      _vm = vm;
      _vm!.addListener(_onVmChanged);
    }
  }

  /// Shows the invalid-selection sheet once per save failure (the error is
  /// consumed right away).
  void _onVmChanged() {
    final items = _vm?.selectionInvalidItems;
    if (items == null || items.isEmpty) return;
    final vm = _vm!;
    vm.clearSelectionInvalidItems();
    showPrizeSelectionInvalidSheet(
      context,
      items: items,
      prizeTitleFor: vm.prizeTitleFor,
    );
  }

  @override
  void dispose() {
    _vm?.removeListener(_onVmChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openRequestScreen() async {
    final vm = context.read<PrizesViewModel>();
    // Land any debounced write BEFORE navigating, so the request screen
    // never opens on a basket the server hasn't been told about.
    await vm.flushSelection();
    if (!mounted) return;
    if (!context.mounted) return;
    context.push(AppRoutes.prizesRequest);
  }

  @override
  Widget build(BuildContext context) {
    // Watch both: the VM for page-local state (search), the provider for
    // the server state it wraps — a provider-only change (e.g. a debounced
    // save landing) must still repaint this tree.
    final vm = context.watch<PrizesViewModel>();
    context.watch<PrizesProvider>();

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      children: [
        Positioned.fill(
          child: FwzRefreshWrapper(
            onRefresh: vm.refresh,
            child: _content(context, vm, theme, l10n),
          ),
        ),

        // "N Added" pill, hidden during a confirmed reservation; bottom-end,
        // so it flips to the left in RTL.
        if (!vm.hasActiveReservation && vm.selectedUnitCount > 0)
          PositionedDirectional(
            end: 16.w,
            bottom: 24.h,
            child: PrizesRequestFab(
              count: vm.selectedUnitCount,
              onTap: _openRequestScreen,
            ),
          ),
      ],
    );
  }

  // Body switch
  Widget _content(
    BuildContext context,
    PrizesViewModel vm,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    // 1. Confirmed request takes over the whole tab.
    final reservation = vm.reservation;
    if (vm.hasActiveReservation && reservation != null) {
      return ConfirmedRequestView(reservation: reservation);
    }

    // 2. First load.
    if (vm.isLoading && vm.allPrizes.isEmpty) {
      return SingleChildScrollView(
        padding: EdgeInsets.only(top: 16.h, bottom: 24.h),
        physics: const ClampingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: const PrizesShimmer(),
      );
    }

    // 3. Load failed with nothing to show.
    if (vm.hasError && vm.allPrizes.isEmpty) {
      return _ErrorState(
        message: vm.errorMessage ?? l10n.prizesLoadError,
        onRetry: vm.refresh,
      );
    }

    // 4. Empty catalog, in a full-height scrollable so pull-to-refresh
    //    still works.
    if (vm.isCatalogEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: const PrizesEmptyState(),
          ),
        ),
      );
    }

    // 5. The grid.
    return _grid(context, vm, theme, l10n);
  }

  Widget _grid(
    BuildContext context,
    PrizesViewModel vm,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final prizes = vm.filteredPrizes;
    final invalidItems = vm.invalidItems;

    return CustomScrollView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _SearchField(
                controller: _searchController,
                onChanged: vm.setQuery,
              ),
              SizedBox(height: 16.h),
              PrizesPointsHeader(
                // Minus the draft cost, so it moves the moment +/- is tapped
                balance: vm.remainingBalance,
                ticketTypeTitle: vm.ticketTypeTitle,
                ticketIconColor: vm.ticketIconColor,
              ),
              SizedBox(height: 16.h),
              // Names every invalid prize, even one hidden by the search
              if (invalidItems.isNotEmpty) ...[
                PrizesInvalidItemsAlert(
                  items: invalidItems,
                  prizeTitleFor: vm.prizeTitleFor,
                ),
                SizedBox(height: 12.h),
              ],
              PrizesInfoBanner(message: l10n.prizesPointsResetNotice),
              if (vm.showNotEnoughPointsBanner) ...[
                SizedBox(height: 12.h),
                PrizesWarningBanner(message: l10n.prizesNotEnoughPoints),
              ],
              if (vm.isRedemptionBlocked) ...[
                SizedBox(height: 12.h),
                PrizesWarningBanner(message: l10n.prizesRedemptionBlocked),
              ],
              SizedBox(height: 24.h),
              Text(
                l10n.prizesAvailableSection.toUpperCase(),
                style: prizesKicker(context),
              ),
              SizedBox(height: 12.h),
            ]),
          ),
        ),

        if (prizes.isEmpty)
          const SliverToBoxAdapter(child: PrizesSearchEmptyState())
        else
          SliverToBoxAdapter(
            // Manual rows, not a SliverGrid (see _PrizesGrid)
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _PrizesGrid(prizes: prizes, vm: vm),
            ),
          ),

        // Clearance for the floating "N Added" pill so the last grid row
        // is never trapped underneath it.
        SliverToBoxAdapter(child: SizedBox(height: 100.h)),
      ],
    );
  }
}

/// Grid as rows of Expanded cards (like ActivationsPage._Grid), so cards
/// size to content; a SliverGrid's fixed aspect ratio overflowed them.
class _PrizesGrid extends StatelessWidget {
  final List<PrizeModel> prizes;
  final PrizesViewModel vm;

  const _PrizesGrid({required this.prizes, required this.vm});

  // Cards are ~168.w on phones; the 160 floor keeps an extra column from
  // squeezing them. 2-6 columns (6 stops ultra-wide rows of tiny tiles).
  static const double _minCardWidth = 160;
  static const int _minColumns = 2;
  static const int _maxColumns = 6;

  int _columnsFor(double availableWidth) {
    final gap = 16.w;
    final n = ((availableWidth + gap) / (_minCardWidth + gap)).floor();
    return n.clamp(_minColumns, _maxColumns);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(constraints.maxWidth);
        final rows = <Widget>[];
        for (var i = 0; i < prizes.length; i += columns) {
          final rowChildren = <Widget>[];
          for (var col = 0; col < columns; col++) {
            final index = i + col;
            if (col > 0) rowChildren.add(SizedBox(width: 16.w));
            rowChildren.add(
              Expanded(
                child: index < prizes.length
                    ? _buildCard(context, prizes[index])
                    : const SizedBox.shrink(),
              ),
            );
          }
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              // IntrinsicHeight + stretch: every card in a row matches the
              // tallest without ever being squeezed.
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rowChildren,
                ),
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }

  Widget _buildCard(BuildContext context, PrizeModel prize) {
    final invalidItem = vm.invalidItemFor(prize.id);
    return PrizeCard(
      prize: prize,
      state: vm.cardStateFor(prize),
      invalidMessage: invalidItem == null
          ? null
          : prizeInvalidItemMessage(
              invalidItem,
              prize.title,
              AppLocalizations.of(context)!,
            ),
      quantity: vm.quantityOf(prize.id),
      // Per prize, so only the tapped card shows a spinner
      isSelectionPending: vm.isPrizeSelectionPending(prize.id),
      canAffordOneMore: vm.canAffordOneMore(prize),
      onTap: () => showPrizeDetailSheet(
        context,
        prize: prize,
        initialQuantity: vm.quantityOf(prize.id),
        // Browsing is public; building a request needs an account.
        onAdd: (qty) =>
            AuthGate.guard(context, () => vm.setQuantity(prize.id, qty)),
      ),
      onIncrement: () => AuthGate.guard(context, () => vm.increment(prize.id)),
      onDecrement: () => vm.decrement(prize.id),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final hint = p.textTertiary;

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
            color: hint,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: p.textPrimary),
              cursorColor: p.actionPrimaryBg,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: l10n.prizesSearchHint,
                hintStyle: context.eventText
                    .style(EventTextKind.bodyLgMedium)
                    .copyWith(color: hint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 100.h),
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      children: [
        PhosphorIcon(
          PhosphorIconsRegular.warningCircle,
          size: 56.r,
          color: context.eventColors.statusDangerFg,
        ),
        SizedBox(height: 16.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: context.eventText
              .style(EventTextKind.bodyMd)
              .copyWith(color: context.eventColors.textSecondary),
        ),
        SizedBox(height: 24.h),
        PrizesButton(text: l10n.prizesRetry, onPressed: onRetry),
      ],
    );
  }
}
