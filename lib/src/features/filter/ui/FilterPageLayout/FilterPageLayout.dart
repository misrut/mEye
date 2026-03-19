import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/models/PageState.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class FilterPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<List, String> listKey = const Param('listKey');
  final Param<String, String> categoryTitle = const Param('categoryTitle');
  final Param<String, String> innerListKey = const Param('innerListKey');
  final Param<String, String> optionTitle = const Param('optionTitle');
  final Param<String, String> optionValueKey = const Param('optionValueKey', defaultValue: 'id');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<String, String> selectedFiltersKey = const Param('selectedFiltersKey');
  final Param<dynamic, dynamic> clearFilterAction = const Param('clearFilterAction');
  final Param<dynamic, dynamic> applyFilterAction = const Param('applyFilterAction');

  static const String componentName = 'filterPageLayout';
  static const String typeValue = 'filter';
  @override
  String get getComponentName => componentName;

  const FilterPageLayout({
    super.key,
    required super.componentConfig,
  });

  const FilterPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  static const double _filterBottomBarHeight = 72;

  @override
  List<Widget> buildPopups({
    required BuildContext context,
    required MiState state,
    required BoxConstraints constraints,
  }) {
    if (state.pageState == PageState.loading) return [];
    final String? selectedFiltersKeyRaw = getRawValue(selectedFiltersKey);
    final dynamic applyAction = resolveParam(applyFilterAction);
    final dynamic clearAction = resolveParam(clearFilterAction);
    return [
      Align(
        alignment: Alignment.bottomCenter,
        child: _buildFilterBottomBar(
          context: context,
          state: state,
          selectedFiltersKeyRaw: selectedFiltersKeyRaw,
          applyFilterAction: applyAction,
          clearFilterAction: clearAction,
        ),
      ),
    ];
  }

  Widget _buildFilterBottomBar({
    required BuildContext context,
    required MiState state,
    required String? selectedFiltersKeyRaw,
    dynamic applyFilterAction,
    dynamic clearFilterAction,
  }) {
    final Color surface = resolveColor('surface') ?? Colors.white;
    final Color surfaceContainerHigh = resolveColor('surfaceContainerHigh') ?? Colors.grey;
    final Color primary = resolveColor('primary') ?? resolveColor('accent') ?? Theme.of(context).colorScheme.primary;
    final Color onPrimary = resolveColor('onPrimary') ?? Theme.of(context).colorScheme.onPrimary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: surface,
        border: Border(
          top: BorderSide(color: surfaceContainerHigh, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  if (cubit == null || selectedFiltersKeyRaw == null) return;
                  final String keyForUpdate = selectedFiltersKeyRaw.startsWith(r'$')
                      ? selectedFiltersKeyRaw
                      : '\${$selectedFiltersKeyRaw}';
                  cubit!.updateData(
                    key: keyForUpdate,
                    value: <String, List<dynamic>>{},
                    widgetArgs: widgetArgs,
                  );

                  final bool hasAction = clearFilterAction != null &&
                      switch (clearFilterAction) {
                        List list => list.isNotEmpty,
                        _ => true,
                      };
                  if (hasAction) {
                    // Use the cubit's updated state data so the custom clear action
                    // sees the cleared filters.
                    await cubit!.resolveAction(
                      action: clearFilterAction,
                      data: cubit!.state.data,
                      widgetArgs: widgetArgs,
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: surfaceContainerHigh),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Clear filter'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton(
                onPressed: () async {
                  final bool hasAction = applyFilterAction != null &&
                      switch (applyFilterAction) {
                        List list => list.isNotEmpty,
                        _ => true,
                      };
                  if (hasAction && cubit != null) {
                    await cubit!.resolveAction(
                      action: applyFilterAction,
                      data: state.data,
                      widgetArgs: widgetArgs,
                    );
                  } else {
                    if (context.mounted) context.pop();
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Apply filter'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget buildPageLayout(BuildContext context, MiState state) {
    if (state.pageState == PageState.loading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: resolveColor('primary') ?? resolveColor('accent'),
              ),
            ),
            const SizedBox(height: 16),
            MiText(
              componentConfig: componentConfig.copyWith(
                config: {'text': 'Loading filters...', 'size': 14, 'color': 't5'},
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        if (resolveParam(header) != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
            child: resolveParam(header)!,
          ),
        Expanded(
          child: _FilterPageLayoutBody(
            layout: this,
            state: state,
          ),
        ),
        SizedBox(height: _filterBottomBarHeight + MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}

class _FilterPageLayoutBody extends StatefulWidget {
  final FilterPageLayout layout;
  final MiState state;

  const _FilterPageLayoutBody({
    required this.layout,
    required this.state,
  });

  @override
  State<_FilterPageLayoutBody> createState() => _FilterPageLayoutBodyState();
}

class _FilterPageLayoutBodyState extends State<_FilterPageLayoutBody> {
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final FilterPageLayout layout = widget.layout;
    final MiState state = widget.state;
    final List listData = layout.resolveParam(layout.listKey) ?? [];

    if (listData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.filter_list_off_rounded,
              size: 48,
              color: layout.resolveColor('outline') ?? layout.resolveColor('t4') ?? Colors.grey,
            ),
            const SizedBox(height: 12),
            MiText(
              componentConfig: layout.componentConfig.copyWith(
                config: {
                  'text': 'No filters',
                  'size': 16,
                  'color': 't4',
                  'weight': 500,
                },
              ),
            ),
          ],
        ),
      );
    }

    final int selectedIndex = _selectedCategoryIndex.clamp(0, listData.length - 1);
    if (selectedIndex != _selectedCategoryIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _selectedCategoryIndex = selectedIndex);
      });
    }

    final String? rawListKey = layout.getRawValue(layout.listKey);
    final String? rawInnerListKey = layout.getRawValue(layout.innerListKey);
    final String innerKey = rawInnerListKey != null ? DataUtil.extractKey(key: rawInnerListKey) : 'options';
    final dynamic categoryItem = listData[selectedIndex];
    final List optionsList = (categoryItem is Map && categoryItem[innerKey] is List)
        ? List.from(categoryItem[innerKey] as List)
        : [];

    final bool isSearchable = layout.resolveParam(layout.searchable) ?? false;
    final String searchLower = _searchQuery.trim().toLowerCase();
    final List filteredOptions = isSearchable && searchLower.isNotEmpty
        ? optionsList.where((opt) {
            String label = '';
            if (opt is Map) {
              label = (opt['label'] ?? opt['name'] ?? opt['title'] ?? opt['id'] ?? '').toString();
            } else {
              label = opt.toString();
            }
            return label.toLowerCase().contains(searchLower);
          }).toList()
        : optionsList;

    final String? selectedFiltersKeyRaw =
        layout.getRawValue(layout.selectedFiltersKey);
    final String selectedFiltersDataKey = selectedFiltersKeyRaw != null
        ? (selectedFiltersKeyRaw.startsWith(r'$')
            ? DataUtil.extractKey(key: selectedFiltersKeyRaw)
            : selectedFiltersKeyRaw)
        : 'selectedFilters';

    // `applyFilterAction` can legitimately send `null` for unselected categories.
    // Coerce the incoming shape into `Map<String, List<dynamic>>` so the UI
    // can safely call `selectedFilters[categoryKey]` and run `contains(...)`.
    final dynamic selectedFiltersData = state.data[selectedFiltersDataKey];
    final Map<String, List<dynamic>> selectedFilters = <String, List<dynamic>>{};
    if (selectedFiltersData is Map) {
      selectedFiltersData.forEach((key, value) {
        final String category = key.toString();
        if (value == null) {
          selectedFilters[category] = <dynamic>[];
        } else if (value is List) {
          selectedFilters[category] = List<dynamic>.from(value);
        } else {
          // Fallback: treat a single non-list value as one selected item.
          selectedFilters[category] = <dynamic>[value];
        }
      });
    }
    final Map selectedCategoryArgs = DataUtil.updateWidgetArgs(
      layout.widgetArgs ?? {},
      rawListKey != null ? [rawListKey, '\${[$selectedIndex]}'] : [],
    );
    final String categoryTitleResolved = layout.resolveParam(layout.categoryTitle, widgetArgs: selectedCategoryArgs)?.toString().trim() ?? '';
    final String categoryKey = categoryTitleResolved.isNotEmpty ? categoryTitleResolved : selectedIndex.toString();
    final List<dynamic> selectedForCategory = List<dynamic>.from(selectedFilters[categoryKey] ?? []);
    final String? optionValueKeyResolved = layout.resolveParam(layout.optionValueKey)?.toString();

    final Color? primaryColor = layout.resolveColor('primary') ?? layout.resolveColor('accent');
    final Color? onSurfaceVariantColor = layout.resolveColor('onSurfaceVariant') ?? layout.resolveColor('t5');
    final Color? outlineColor = layout.resolveColor('outline') ?? layout.resolveColor('t3');
    final Color? primaryContainerColor = layout.resolveColor('primaryContainer') ?? layout.resolveColor('lightAccent');
    final Color? cardShadowColor = layout.resolveColor('cardShadow');
    final Color? whiteColor = layout.resolveColor('white');
    final Color borderColor = outlineColor ?? const Color(0xFFE8E8E8);

    final Color? bgColor = layout.resolveColor('bgColor');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            child: Container(
              decoration: BoxDecoration(
                color: whiteColor ?? Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: borderColor,
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: cardShadowColor ?? Colors.black.withOpacity(0.055),
                    blurRadius: 14,
                    offset: const Offset(2, 3),
                  ),
                  BoxShadow(
                    color: cardShadowColor ?? Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: listData.length,
                itemBuilder: (context, index) {
                  final Map itemArgs = DataUtil.updateWidgetArgs(
                    layout.widgetArgs ?? {},
                    rawListKey != null ? [rawListKey, '\${[$index]}'] : [],
                  );
                  final String title = layout.resolveParam(layout.categoryTitle, widgetArgs: itemArgs)?.toString() ?? '';
                  final bool isSelected = index == selectedIndex;
                  return Material(
                    color: isSelected
                        ? (primaryContainerColor ?? primaryColor?.withOpacity(0.1) ?? const Color(0xFFF5F5F5))
                        : Colors.transparent,
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategoryIndex = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                        decoration: BoxDecoration(
                          border: isSelected
                              ? Border(
                                  left: BorderSide(
                                    color: primaryColor ?? const Color(0xFF008445),
                                    width: 3,
                                  ),
                                )
                              : null,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: MiText(
                            componentConfig: layout.componentConfig.copyWith(
                              config: {
                                'text': title,
                                'size': isSelected ? 15 : 14,
                                'color': isSelected ? 'primary' : 't5',
                                'weight': isSelected ? 600 : 400,
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Container(
            color: bgColor ?? const Color(0xFFF8F9FA),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isSearchable)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 20, 12),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search options...',
                        hintStyle: TextStyle(
                          color: onSurfaceVariantColor?.withOpacity(0.65) ?? Colors.grey[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.search_rounded,
                            size: 22,
                            color: onSurfaceVariantColor ?? Colors.grey[600],
                          ),
                        ),
                        filled: true,
                        fillColor: whiteColor ?? Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: outlineColor?.withOpacity(0.5) ?? Colors.grey[300]!, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: primaryColor ?? const Color(0xFF008445), width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        isDense: true,
                        counterText: '',
                      ),
                      onChanged: (value) => setState(() => _searchQuery = value),
                    ),
                  ),
                Expanded(
                  child: filteredOptions.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 44,
                                  color: (onSurfaceVariantColor ?? const Color(0xFF9E9E9E)).withOpacity(0.6),
                                ),
                                const SizedBox(height: 12),
                                MiText(
                                  componentConfig: layout.componentConfig.copyWith(
                                    config: {
                                      'text': isSearchable && searchLower.isNotEmpty
                                          ? 'No options match your search'
                                          : 'No options in this category',
                                      'size': 15,
                                      'color': 't4',
                                      'weight': 400,
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(6, 8, 20, 32),
                          itemCount: filteredOptions.length,
                          itemBuilder: (context, optIndex) {
                            final dynamic option = filteredOptions[optIndex];
                            final int originalIndex = optionsList.indexOf(option);
                            final Map optionArgs = DataUtil.updateWidgetArgs(
                              layout.widgetArgs ?? {},
                              rawListKey != null
                                  ? [rawListKey, '\${[$selectedIndex]}', rawInnerListKey ?? 'options', '\${[$originalIndex]}']
                                  : [],
                            );
                            final String optionLabel = layout.resolveParam(layout.optionTitle, widgetArgs: optionArgs)?.toString() ?? '';
                            final dynamic optionValue = _optionValue(option, originalIndex, valueKey: optionValueKeyResolved);
                            final bool isChecked = selectedForCategory.contains(optionValue);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Material(
                                color: whiteColor?.withOpacity(0.8) ?? Colors.white.withOpacity(0.9),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: InkWell(
                                  onTap: () {
                                    _toggleOption(
                                      layout: layout,
                                      categoryKey: categoryKey,
                                      optionValue: optionValue,
                                      selectedForCategory: selectedForCategory,
                                      selectedFilters: selectedFilters,
                                      selectedFiltersKeyRaw: selectedFiltersKeyRaw,
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                                    child: Row(
                                      children: [
                                        Checkbox(
                                          value: isChecked,
                                          onChanged: (bool? value) {
                                            _toggleOption(
                                              layout: layout,
                                              categoryKey: categoryKey,
                                              optionValue: optionValue,
                                              selectedForCategory: selectedForCategory,
                                              selectedFilters: selectedFilters,
                                              selectedFiltersKeyRaw: selectedFiltersKeyRaw,
                                            );
                                          },
                                          activeColor: primaryColor ?? const Color(0xFF008445),
                                          checkColor: layout.resolveColor('white') ?? layout.resolveColor('onPrimary') ?? Colors.white,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: MiText(
                                            componentConfig: layout.componentConfig.copyWith(
                                              config: {
                                                'text': optionLabel,
                                                'size': 14,
                                                'color': 'onSurface',
                                                'weight': 400,
                                                'maxLines': 3,
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  dynamic _optionValue(dynamic option, int index, {String? valueKey}) {
    if (option is Map) {
      if (valueKey != null && valueKey.isNotEmpty && option[valueKey] != null) {
        return option[valueKey];
      }
      if (option['id'] != null) return option['id'];
      if (option['value'] != null) return option['value'];
      if (option['label'] != null) return option['label'];
      if (option['name'] != null) return option['name'];
    }
    return option.toString().isEmpty ? index : option;
  }

  void _toggleOption({
    required FilterPageLayout layout,
    required String categoryKey,
    required dynamic optionValue,
    required List<dynamic> selectedForCategory,
    required Map<String, List<dynamic>> selectedFilters,
    required String? selectedFiltersKeyRaw,
  }) {
    final MiCubit? cubit = layout.cubit;
    if (cubit == null || selectedFiltersKeyRaw == null) return;

    final List<dynamic> newList = List<dynamic>.from(selectedForCategory);
    if (newList.contains(optionValue)) {
      newList.remove(optionValue);
    } else {
      newList.add(optionValue);
    }
    final Map<String, List<dynamic>> newMap = Map<String, List<dynamic>>.from(selectedFilters);
    newMap[categoryKey] = newList;

    final String keyForUpdate = selectedFiltersKeyRaw.startsWith(r'$')
        ? selectedFiltersKeyRaw
        : '\${$selectedFiltersKeyRaw}';
    cubit.updateData(
      key: keyForUpdate,
      value: newMap,
      widgetArgs: layout.widgetArgs,
    );
  }
}
