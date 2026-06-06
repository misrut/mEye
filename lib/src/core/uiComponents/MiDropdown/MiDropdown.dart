import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidgetOld.dart';
import 'package:meye/src/core/uiComponents/MiTooltipButton/MiTooltipButton.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class MiDropdown extends MiStatefulWidgetOld {
  final ParamDeprecated<dynamic, String>? value;
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<String, String>? labelBehavior; // hide, separate, inline
  final ParamDeprecated<double, num>? fontSize;
  final ParamDeprecated<Color, String>? fillColor;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<Color, String>? borderColor;
  final ParamDeprecated<Color, String>? focusBorderColor;
  final ParamDeprecated<bool, bool>? isRequired;
  final ParamDeprecated<bool, bool>? searchable;
  final ParamDeprecated<bool, bool>? multiSelect;
  final ParamDeprecated<List, List>? items;
  final ParamDeprecated<Map, Map>? apiForItems;
  final ParamDeprecated<String, String>? itemValueKey;
  final ParamDeprecated<String, String>? itemDisplayKey;
  final ParamDeprecated? onChangedAction;
  final ParamDeprecated<String, String>? uniqueId;
  final ParamDeprecated<String, String>? helperText;
  final ParamDeprecated<double, num>? helperFontSize;
  final ParamDeprecated<dynamic, dynamic>? helperAction;
  final ParamDeprecated<String, String>? helperColor;
  final ParamDeprecated<Map, Map>? prefixWidget;

  const MiDropdown({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.value,
    required this.label,
    required this.labelBehavior,
    required this.fontSize,
    required this.fillColor,
    required this.borderRadius,
    required this.borderColor,
    required this.focusBorderColor,
    required this.isRequired,
    required this.searchable,
    required this.multiSelect,
    required this.items,
    required this.apiForItems,
    required this.itemValueKey,
    required this.itemDisplayKey,
    required this.onChangedAction,
    required this.uniqueId,
    this.helperText,
    this.helperFontSize,
    this.helperAction,
    this.helperColor,
    this.prefixWidget,
  });

  @override
  String get componentName => 'dropdown';

  @override
  String get uniqueKey =>
      "${resolveParam(uniqueId)}${resolveParam(label)?.hashCode}${items?.value.hashCode}${apiForItems?.value.toString().substring(0, 20).hashCode}${widgetArgs?["keys"]?.toString().hashCode ?? ""}";

  static const String valueKey = 'value';
  static const String displayKey = 'display';
  static const String indexKey = '_index';
  static const String fullDataKey = '_fullData';

  final StateVariable<PageState> status =
      const StateVariable('status', PageState.loading);
  final StateVariable<List> dropdownItems = const StateVariable('items', []);
  final StateVariable<Map?> selectedItem =
      const StateVariable('selectedItem', null);
  final StateVariable<List> selectedItems =
      const StateVariable('selectedItems', []);

  @override
  List<StateVariable> get getStateVariables =>
      [status, dropdownItems, selectedItem, selectedItems];

  Future<List<Map>?> getItemsFromApi() async {
    try {
      var resolvedApiForItems = resolveParam(apiForItems);
      if (resolvedApiForItems != null) {
        resolvedApiForItems['stateKey'] = '\${response}';
        resolvedApiForItems['showLoader'] = false;
        Map? tempData = {};
        tempData = await cubit?.executeAction(
          action: resolvedApiForItems,
          data: cubit?.state.data ?? {},
          widgetArgs: {},
        );
        var response = tempData?['response'];
        if (response is List) {
          return response.cast<Map>();
        }
      }
      return [];
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> initState() async {
    try {
      List<Map> finalItems = [];
      List? resolvedItems = resolveParam(items);
      String? resolvedItemValueKey;
      String? resolvedItemDisplayKey;
      if (itemDisplayKey?.value != null && itemValueKey?.value != null) {
        resolvedItemValueKey =
            DataUtil.extractKey(key: itemValueKey?.value ?? '');
        resolvedItemDisplayKey =
            DataUtil.extractKey(key: itemDisplayKey?.value ?? '');
      }
      if (resolvedItems != null) {
        if (resolvedItems.isNotEmpty) {
          if (resolvedItems.first is Map) {
            for (int i = 0; i < resolvedItems.length; i++) {
              final e = resolvedItems[i];
              finalItems.add({
                valueKey: e[resolvedItemValueKey!],
                displayKey: e[resolvedItemDisplayKey!],
                indexKey: i,
                fullDataKey: e,
              });
            }
          } else {
            for (int i = 0; i < resolvedItems.length; i++) {
              final e = resolvedItems[i];
              finalItems.add({
                valueKey: e,
                displayKey: e,
                indexKey: i,
                fullDataKey: e,
              });
            }
          }
        }
      } else {
        List? apiItems = await getItemsFromApi();
        if (apiItems != null) {
          if (apiItems.isNotEmpty && apiItems.first is Map) {
            for (int i = 0; i < apiItems.length; i++) {
              final Map e = apiItems[i];
              finalItems.add({
                valueKey: e[resolvedItemValueKey!],
                displayKey: e[resolvedItemDisplayKey!],
                indexKey: i,
                fullDataKey: e,
              });
            }
          } else {
            for (int i = 0; i < apiItems.length; i++) {
              final e = apiItems[i];
              finalItems.add({
                valueKey: e,
                displayKey: e,
                indexKey: i,
                fullDataKey: e,
              });
            }
          }
        } else {
          update(status, PageState.error);
          return;
        }
      }
      if (resolveParam(multiSelect) != true) {
        if (!(resolveParam(isRequired) ?? false) || finalItems.isEmpty) {
          // Set null value
          finalItems.insert(0, {
            valueKey: null,
            displayKey: 'No ${resolveParam(label)}',
            fullDataKey: null,
          });
        }
      }
      update(dropdownItems, finalItems);
      setSelectedItem();
      update(status, PageState.success);
    } catch (_) {
      update(status, PageState.error);
    }
  }

  void setSelectedItem() {
    List<Map> dropdownItems =
        get(this.dropdownItems).map((e) => Map.from(e)).toList();
    var resolvedValue = resolveParam(value);
    if (resolveParam(multiSelect) == true) {
      List<Map> selectedItems = [];
      if ((resolvedValue as List? ?? []).isNotEmpty) {
        try {
          selectedItems = dropdownItems
              .where(
                (element) =>
                    resolvedValue!.contains(element[valueKey]) ||
                    resolvedValue
                        .where((e) =>
                            (e is Map) &&
                            (e[DataUtil.extractKey(key: itemValueKey?.value)] ==
                                element[valueKey]))
                        .isNotEmpty,
              )
              .toList();
        } catch (_) {}
      }
      List valueList = selectedItems.map((e) => e[valueKey]).toList();
      cubit?.updateData(
        key: value?.value,
        value: valueList,
        widgetArgs: widgetArgs,
      );
      update(this.selectedItems, selectedItems);
    } else {
      Map? selectedItem;
      if (resolvedValue != null) {
        try {
          selectedItem = dropdownItems.firstWhere(
            (element) => element[valueKey] == resolvedValue,
          );
        } catch (_) {}
      }
      if (selectedItem != null) {
        cubit?.updateData(
          key: value?.value,
          value: selectedItem[valueKey],
          widgetArgs: widgetArgs,
        );
        update(this.selectedItem, selectedItem);
      }
    }
  }

  List<DropdownMenuItem<dynamic>> getDropdownMenuItems() {
    List<DropdownMenuItem<dynamic>> dropMenuItems = get(dropdownItems)
        .map((e) => DropdownMenuItem<dynamic>(
              value: e[valueKey],
              child: Text(
                '${e[displayKey]}',
              ),
            ))
        .toList();
    return dropMenuItems;
  }

  refreshItems() async {
    initWidget();
    await initState();
    update(initialized, true);
  }

  @override
  Widget buildStatefulWidget(BuildContext context) {
    if (get(status) != PageState.success) {
      return const SizedBox.shrink();
    }
    double resolvedFontSize = resolveParam(fontSize) ?? 15;
    String resolvedLabelBehaviour = resolveParam(labelBehavior) ?? "inline";
    double resolvedBorderRadius = resolveParam(borderRadius) ?? 8;
    Color resolvedBorderColor =
        resolveParam(borderColor) ?? resolveColor('outline') ?? Colors.black;
    Color resolvedFocusBorderColor = resolveParam(focusBorderColor) ??
        resolveColor('accent') ??
        Colors.black;
    Color? resolvedFillColor = resolveParam(fillColor);
    if (items?.value is Map) {
      refreshItems();
    }
    if (resolveParam(multiSelect) == true) {
      List valueList = get(selectedItems).map((e) => e[valueKey]).toList();
      var resolvedValue = resolveParam(value);
      if (!listEquals(valueList, resolvedValue)) {
        setSelectedItem();
      }
    } else {
      if (get(selectedItem)?[valueKey] != resolveParam(value)) {
        setSelectedItem();
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && resolvedLabelBehaviour == "top")
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Row(
              children: [
                Text(
                  resolveParam(label)!,
                  style: TextStyle(
                    color: resolveColor('t4'),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                !(resolveParam(isRequired) ?? false)
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          '*',
                          style: TextStyle(
                            color: resolveColor('red'),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ],
            ),
          ),
        if (resolveParam(multiSelect) == true)
          DropdownSearch<dynamic>.multiSelection(
            items: (filter, infiniteScrollProps) async {
              return get(dropdownItems);
            },
            selectedItems: get(selectedItems),
            compareFn: (a, b) => a?[valueKey] == b?[valueKey],
            itemAsString: (item) => '${item[displayKey]}',
            onSelected: (newValue) {
              update(selectedItems, newValue);
              List valueList = newValue.map((e) => e[valueKey]).toList();
              cubit?.invokeAction(
                action: [
                  {
                    "actionType": "updateData",
                    "key": value?.value,
                    "value": valueList,
                  },
                  resolveParam(onChangedAction),
                ],
                widgetArgs: widgetArgs,
              );
            },
            validator: (value) {
              if (resolveParam(isRequired) ?? false) {
                if (value == null) {
                  return 'This field is required';
                }
              }
              return null;
            },
            popupProps: getMultiSelectionPopupProps(),
            decoratorProps: getDropdownDecoratorProps(
              resolvedFontSize,
              resolvedBorderRadius,
              resolvedBorderColor,
              resolvedFocusBorderColor,
              resolvedFillColor,
            ),
          )
        else
          DropdownSearch<dynamic>(
            items: (filter, infiniteScrollProps) async {
              return get(dropdownItems);
            },
            selectedItem: get(selectedItem),
            compareFn: (a, b) => a?[valueKey] == b?[valueKey],
            itemAsString: (item) => '${item[displayKey]}',
            autoValidateMode: AutovalidateMode.onUserInteraction,
            onSelected: (newValue) async {
              await cubit?.invokeAction(
                action: [
                  {
                    "actionType": "updateData",
                    "key": value?.value,
                    "value": newValue?[valueKey],
                  },
                  resolveParam(onChangedAction),
                ],
                widgetArgs: widgetArgs,
              );
              update(selectedItem, newValue);
            },
            validator: (value) {
              if (resolveParam(isRequired) ?? false) {
                if (value?[valueKey] == null) {
                  return 'This field is required';
                }
              }
              return null;
            },
            popupProps: getSingleSelectionPopupProps(),
            decoratorProps: getDropdownDecoratorProps(
              resolvedFontSize,
              resolvedBorderRadius,
              resolvedBorderColor,
              resolvedFocusBorderColor,
              resolvedFillColor,
            ),
          )
      ],
    );
  }

  DropDownDecoratorProps getDropdownDecoratorProps(
      double resolvedFontSize,
      double resolvedBorderRadius,
      Color resolvedBorderColor,
      Color resolvedFocusBorderColor,
      Color? resolvedFillColor) {
    return DropDownDecoratorProps(
      decoration: InputDecoration(
        helper: resolveParam(helperText) != null
            ? MiTooltipButton.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                helperText: resolveParam(helperText),
                fontSize: resolveParam(helperFontSize),
                action: resolveParam(helperAction),
                color: resolveParam(helperColor) ?? 't4',
              )
            : const SizedBox.shrink(),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              resolveParam(label)!,
              style: TextStyle(
                color: resolveColor('t4'),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            !(resolveParam(isRequired) ?? false)
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Text(
                      '*',
                      style: TextStyle(
                        color: resolveColor('red'),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ],
        ),
        labelStyle: TextStyle(
          fontSize: resolvedFontSize,
          fontWeight: FontWeight.w400,
          color: resolveColor('t4'),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(resolvedBorderRadius),
          borderSide: BorderSide(
            color: resolvedBorderColor,
            width: 0.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(resolvedBorderRadius),
          borderSide: BorderSide(
            color: resolvedFocusBorderColor,
          ),
        ),
        filled: resolvedFillColor == null ? false : true,
        fillColor: resolvedFillColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(resolvedBorderRadius),
          // borderSide: BorderSide.none,
        ),
        // enabledBorder: OutlineInputBorder(
        //   borderRadius: BorderRadius.circular(15),
        //   borderSide: BorderSide.none,
        // ),
        // focusedBorder: OutlineInputBorder(
        //   borderRadius: BorderRadius.circular(15),
        //   borderSide: BorderSide(color: CustomTheme.red, width: 2),
        // ),
      ),
    );
  }

  String? getRawItemsKey() {
    return stateKey('items');
  }

  PopupProps<dynamic> getSingleSelectionPopupProps() {
    return PopupProps.menu(
      showSearchBox: resolveParam(searchable) ?? false,
      fit: FlexFit.loose,
      itemBuilder: prefixWidget != null ? buildPopupItem : null,
    );
  }

  MultiSelectionPopupProps<dynamic> getMultiSelectionPopupProps() {
    return MultiSelectionPopupProps.menu(
      showSearchBox: resolveParam(searchable) ?? false,
      fit: FlexFit.loose,
      itemBuilder: prefixWidget != null ? buildPopupItem : null,
    );
  }

  Widget buildPopupItem(
    BuildContext context,
    dynamic item,
    bool isDisabled,
    bool isSelected,
  ) {
    final displayText = '${item[displayKey]}';
    final int? itemIndex = item[indexKey];
    final rawItemsKey = getRawItemsKey();
    double resolvedFontSize = resolveParam(fontSize) ?? 15;

    Widget label = Text(
      displayText,
      style: TextStyle(
        color: isDisabled ? resolveColor('t4')?.withOpacity(0.5) : null,
        fontSize: resolvedFontSize,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
    );

    if (prefixWidget != null && itemIndex != null && rawItemsKey != null) {
      final Map newWidgetArgs = DataUtil.updateWidgetArgs(
        widgetArgs,
        [rawItemsKey, '\${[$itemIndex]}', '\${$fullDataKey}'],
      );
      final Widget? prefix = buildComponent(
        resolveParam(prefixWidget, widgetArgs: newWidgetArgs),
        newWidgetArgs,
      );
      if (prefix != null) {
        label = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              prefix,
              const SizedBox(width: 12),
              label,
            ],
          ),
        );
      }
    }

    return label;
  }
}
