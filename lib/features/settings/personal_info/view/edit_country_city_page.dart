import 'dart:convert';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/country_codes.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Route args for [EditCountryCityPage].
class EditCountryCityArgs {
  final String initialCountry;
  final String initialCity;
  final Future<bool> Function(String country, String city) onSave;

  const EditCountryCityArgs({
    required this.initialCountry,
    required this.initialCity,
    required this.onSave,
  });
}

/// Country and city pickers from assets/data/cities.json (one source, so
/// names match; country_picker had mismatches). Saves the ISO country code.
class EditCountryCityPage extends StatefulWidget {
  final EditCountryCityArgs args;
  const EditCountryCityPage({super.key, required this.args});

  @override
  State<EditCountryCityPage> createState() => _EditCountryCityPageState();
}

class _EditCountryCityPageState extends State<EditCountryCityPage> {
  String? _selectedCountry;
  String? _selectedCity;

  bool _isSaving = false;
  bool _dataLoading = true; // true while JSON is first loading
  final bool _citiesLoading = false; // Always false
  // The selected country has no cities, so the city step is skipped
  bool _countryHasNoCities = false;
  String? _errorMessage;

  List<String> _countryNames = [];
  List<String> _cities = [];

  // cities.json: { "CountryName": ["City1", "City2", ...] }
  final Map<String, List<String>> _countryMap = {};

  bool get _canSave =>
      !_isSaving &&
      !_dataLoading &&
      !_citiesLoading &&
      (_selectedCountry?.isNotEmpty ?? false) &&
      (_countryHasNoCities || (_selectedCity?.isNotEmpty ?? false));

  // Init
  @override
  void initState() {
    super.initState();
    final c = widget.args.initialCountry.trim();
    final ci = widget.args.initialCity.trim();
    // A stored ISO code ('EG') becomes the display name used as the JSON key
    if (c.isNotEmpty) {
      _selectedCountry = CountryCodes.toDisplayName(c).isNotEmpty
          ? CountryCodes.toDisplayName(c)
          : c;
    }
    if (ci.isNotEmpty) _selectedCity = ci;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dataLoading) _loadData();
  }

  // Load the JSON once
  Future<void> _loadData() async {
    try {
      final raw = await DefaultAssetBundle.of(
        context,
      ).loadString('assets/data/cities.json');
      final Map<String, dynamic> all = jsonDecode(raw) as Map<String, dynamic>;

      for (final entry in all.entries) {
        final name = entry.key.trim();
        if (name.isNotEmpty) {
          _countryMap[name] = (entry.value as List<dynamic>)
              .map((e) => e as String)
              .toList();
        }
      }

      final names = _countryMap.keys.toList()..sort();

      if (!mounted) return;
      setState(() {
        _countryNames = names;
        _dataLoading = false;
      });

      // Pre-populate cities if initial country was set
      if (_selectedCountry != null) _extractCities(_selectedCountry!);
    } catch (_) {
      if (mounted) setState(() => _dataLoading = false);
    }
  }

  // Cities for a country
  void _extractCities(String countryName) {
    final cities = _countryMap[countryName];
    setState(() {
      _cities = cities ?? [];
      _countryHasNoCities = _cities.isEmpty;
      // No cities: clear any city left from the previous country
      if (_countryHasNoCities) _selectedCity = null;
    });
  }

  // Country picker
  Future<void> _openCountryPicker() async {
    if (_dataLoading) return;
    final l10n = AppLocalizations.of(context)!;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => Theme.of(context).scaffoldBackgroundColor,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxxl, fwz: 20),
      ),
      builder: (_) => _PickerSheet(
        title: l10n.selectCountry,
        subtitle: '',
        items: _countryNames,
        selectedItem: _selectedCountry,
        searchHint: l10n.searchCountryRegion,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _selectedCountry = result;
        _selectedCity = null;
        _cities = [];
      });
      _extractCities(result);
    }
  }

  // City picker
  Future<void> _openCityPicker() async {
    if (_selectedCountry == null || _citiesLoading || _dataLoading) return;

    if (_cities.isEmpty) {
      _extractCities(_selectedCountry!);
      if (!mounted) return;
    }

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => Theme.of(context).scaffoldBackgroundColor,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxxl, fwz: 20),
      ),
      builder: (_) => _PickerSheet(
        title: AppLocalizations.of(context)!.selectCity,
        subtitle: _selectedCountry ?? '',
        items: _cities,
        selectedItem: _selectedCity,
        searchHint: AppLocalizations.of(context)!.searchCityHint,
      ),
    );

    if (result != null && mounted) {
      setState(() => _selectedCity = result);
    }
  }

  // Save
  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    // The API takes the ISO alpha-2 code ('Egypt' → 'EG')
    final countryCode = CountryCodes.toCode(_selectedCountry);
    // No cities for the country: save an empty city
    final city = _countryHasNoCities ? '' : (_selectedCity ?? '');
    final success = await widget.args.onSave(countryCode, city);

    if (!mounted) return;
    if (success) {
      context.pop();
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = AppLocalizations.of(context)!.failedToSave;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final border = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText,
    );
    final l10n = AppLocalizations.of(context)!;

    final cityLocked = _selectedCountry == null;

    return Scaffold(
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TopBar(title: l10n.editPersonalInfoTitle, borderColor: border),

            Expanded(
              child: _dataLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Country
                          _SectionLabel(
                            label: l10n.personalInfoCountry,
                            subText: subText,
                            dimmed: false,
                          ),
                          SizedBox(height: 8.h),
                          _DropdownTile(
                            value: _selectedCountry,
                            placeholder: l10n.selectCountry,
                            icon: PhosphorIconsBold.globeSimple,
                            isDisabled: false,
                            isLoading: false,
                            borderColor: border,
                            subText: subText,
                            onTap: _openCountryPicker,
                          ),

                          SizedBox(height: 20.h),

                          // City
                          _SectionLabel(
                            label: l10n.personalInfoCity,
                            subText: subText,
                            dimmed: cityLocked || _countryHasNoCities,
                          ),
                          SizedBox(height: 8.h),
                          _DropdownTile(
                            value: _selectedCity,
                            placeholder: cityLocked
                                ? l10n.selectCountryFirst
                                : _countryHasNoCities
                                ? l10n.noCityAvailable
                                : _citiesLoading
                                ? l10n.loadingCities
                                : l10n.selectCity,
                            icon: PhosphorIconsBold.buildings,
                            isDisabled:
                                cityLocked ||
                                _citiesLoading ||
                                _countryHasNoCities,
                            isLoading: _citiesLoading,
                            borderColor: border,
                            subText: subText,
                            onTap:
                                (cityLocked ||
                                    _citiesLoading ||
                                    _countryHasNoCities)
                                ? null
                                : _openCityPicker,
                          ),

                          // Hint
                          if (_selectedCountry != null &&
                              _selectedCity == null &&
                              !_citiesLoading &&
                              !_countryHasNoCities) ...[
                            SizedBox(height: 10.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 14.r,
                                  color: subText,
                                ),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Text(
                                    l10n.nowSelectCity(_selectedCountry!),
                                    style: context.eventText
                                        .or(
                                          EventTextKind.bodySm,
                                          fwz: theme.textTheme.bodySmall
                                              ?.copyWith(color: subText),
                                        )
                                        ?.copyWith(color: subText),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          // Error
                          if (_errorMessage != null) ...[
                            SizedBox(height: 16.h),
                            Text(
                              _errorMessage!,
                              style: context.eventText
                                  .or(
                                    EventTextKind.bodySm,
                                    fwz: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.error,
                                    ),
                                  )
                                  ?.copyWith(
                                    color: context.eventColorOr(
                                      (p) => p.statusDangerFg,
                                      fwz: () => AppColors.error,
                                    ),
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),

            // Save button
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
              child: CustomButton(
                text: l10n.save,
                isLoading: _isSaving,
                isEnabled: _canSave,
                onPressed: _canSave ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Back button and title.
class _TopBar extends StatelessWidget {
  final String title;
  final Color borderColor;
  const _TopBar({required this.title, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: Container(
              width: 35.r,
              height: 35.r,
              decoration: BoxDecoration(
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
                border: Border.all(
                  color: context.eventColorOr(
                    (p) => p.borderStrong,
                    fwz: () => borderColor,
                  ),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.arrowLeft,
                  size: 20.r,
                  color: context.eventColorOr(
                    (p) => p.textPrimary,
                    fwz: () => theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            title,
            style: context.eventText.or(
              EventTextKind.labelLg,
              fwz: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section label (dimmed when its tile is disabled).
class _SectionLabel extends StatelessWidget {
  final String label;
  final Color subText;
  final bool dimmed;
  const _SectionLabel({
    required this.label,
    required this.subText,
    required this.dimmed,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: context.eventText
          .or(
            EventTextKind.labelLg,
            fwz: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: dimmed ? subText : null,
            ),
          )
          ?.copyWith(color: dimmed ? subText : null),
    );
  }
}

/// Dropdown-style tile that opens a picker sheet.
class _DropdownTile extends StatelessWidget {
  final String? value;
  final String placeholder;
  final IconData icon;
  final bool isDisabled;
  final bool isLoading;
  final Color borderColor;
  final Color subText;
  final VoidCallback? onTap;

  const _DropdownTile({
    required this.value,
    required this.placeholder,
    required this.icon,
    required this.isDisabled,
    required this.isLoading,
    required this.borderColor,
    required this.subText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValue = value != null && value!.isNotEmpty;

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 17.h),
        decoration: BoxDecoration(
          color: isDisabled
              ? context
                    .eventColorOr(
                      (p) => p.bgSurface,
                      fwz: () => theme.colorScheme.secondaryContainer,
                    )
                    .withValues(alpha: 0.5)
              : context.eventColorOr(
                  (p) => p.bgSurface,
                  fwz: () => theme.colorScheme.secondaryContainer,
                ),
          borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 14),
          border: Border.all(
            color: isDisabled
                ? borderColor.withValues(alpha: 0.25)
                : borderColor.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            PhosphorIcon(
              icon,
              size: 18.r,
              color: isDisabled ? subText.withValues(alpha: 0.3) : subText,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                hasValue ? value! : placeholder,
                style: context.eventText
                    .or(
                      EventTextKind.bodyLgMedium,
                      fwz: theme.textTheme.titleMedium?.copyWith(
                        color: hasValue
                            ? context.eventColorOr(
                                (p) => p.textPrimary,
                                fwz: () => theme.colorScheme.onPrimary,
                              )
                            : subText.withValues(alpha: isDisabled ? 0.4 : 1.0),
                        fontWeight: hasValue
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    )
                    ?.copyWith(
                      color: hasValue
                          ? context.eventColorOr(
                              (p) => p.textPrimary,
                              fwz: () => theme.colorScheme.onPrimary,
                            )
                          : subText.withValues(alpha: isDisabled ? 0.4 : 1.0),
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 8.w),
            if (isLoading)
              SizedBox(
                width: 16.r,
                height: 16.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.eventColorOr(
                    (p) => p.actionPrimaryBg,
                    fwz: () => theme.colorScheme.primary,
                  ),
                ),
              )
            else
              PhosphorIcon(
                PhosphorIconsRegular.caretDown,
                size: 16.r,
                color: isDisabled
                    ? subText.withValues(alpha: 0.3)
                    : context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => theme.colorScheme.onSecondaryContainer,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Searchable list sheet, used for both country and city.
class _PickerSheet extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<String> items;
  final String? selectedItem;
  final String searchHint;

  const _PickerSheet({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.selectedItem,
    required this.searchHint,
  });

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  late List<String> _filtered;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = List.from(widget.items);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    setState(() {
      _filtered = q.isEmpty
          ? List.from(widget.items)
          : widget.items
                .where((c) => c.toLowerCase().contains(q.toLowerCase()))
                .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final border = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText,
    );

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),

          // Drag handle
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: border,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 16.h),

          // Title row
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Text(
                  widget.title,
                  style: context.eventText.or(
                    EventTextKind.labelLg,
                    fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (widget.subtitle.isNotEmpty) ...[
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      '— ${widget.subtitle}',
                      style: context.eventText
                          .or(
                            EventTextKind.bodyMd,
                            fwz: theme.textTheme.bodyMedium?.copyWith(
                              color: subText,
                            ),
                          )
                          ?.copyWith(color: subText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 12.h),

          // Search field
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              autofocus: true,
              style: context.eventText.or(
                EventTextKind.bodyMd,
                fwz: theme.textTheme.bodyMedium,
              ),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                hintStyle: context.eventText
                    .or(
                      EventTextKind.bodyMd,
                      fwz: theme.textTheme.bodyMedium?.copyWith(color: subText),
                    )
                    ?.copyWith(color: subText),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: subText,
                  size: 20.r,
                ),
                filled: true,
                fillColor: context.eventColorOr(
                  (p) => p.bgSurface,
                  fwz: () => theme.colorScheme.secondaryContainer,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: context.eventRadii.or(
                    EventRadiusToken.md,
                    fwz: 12,
                  ),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: context.eventRadii.or(
                    EventRadiusToken.md,
                    fwz: 12,
                  ),
                  borderSide: BorderSide(
                    color: border.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: context.eventRadii.or(
                    EventRadiusToken.md,
                    fwz: 12,
                  ),
                  borderSide: BorderSide(
                    color: context.eventColorOr(
                      (p) => p.actionPrimaryBg,
                      fwz: () => theme.colorScheme.primary,
                    ),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 8.h),

          // List
          Expanded(child: _buildList(theme, subText)),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildList(ThemeData theme, Color subText) {
    if (widget.items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Text(
            AppLocalizations.of(context)!.pickerNoItems,
            style: context.eventText
                .or(
                  EventTextKind.bodyMd,
                  fwz: theme.textTheme.bodyMedium?.copyWith(color: subText),
                )
                ?.copyWith(color: subText),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (_filtered.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.pickerNoResults(_search.text),
          style: context.eventText
              .or(
                EventTextKind.bodyMd,
                fwz: theme.textTheme.bodyMedium?.copyWith(color: subText),
              )
              ?.copyWith(color: subText),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      itemCount: _filtered.length,
      itemBuilder: (_, i) {
        final item = _filtered[i];
        final isSelected = item == widget.selectedItem;
        return ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
          title: Text(
            item,
            style: context.eventText
                .or(
                  EventTextKind.labelLg,
                  fwz: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected
                        ? context.eventColorOr(
                            (p) => p.actionPrimaryBg,
                            fwz: () => theme.colorScheme.primary,
                          )
                        : null,
                  ),
                )
                ?.copyWith(
                  color: isSelected
                      ? context.eventColorOr(
                          (p) => p.actionPrimaryBg,
                          fwz: () => theme.colorScheme.primary,
                        )
                      : null,
                ),
          ),
          trailing: isSelected
              ? Icon(
                  Icons.check_rounded,
                  color: context.eventColorOr(
                    (p) => p.actionPrimaryBg,
                    fwz: () => theme.colorScheme.primary,
                  ),
                  size: 18.r,
                )
              : null,
          onTap: () => Navigator.of(context).pop(item),
        );
      },
    );
  }
}
