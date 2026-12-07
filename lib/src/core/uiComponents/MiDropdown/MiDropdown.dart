import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:meye/src/core/uiComponents/MiTooltipButton/MiTooltipButton.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class MiDropdown extends MiStatefulWidget {
  final Param<dynamic, String> value = const Param('value');
  final Param<String, String> label = const Param('label');
  final Param<String, String> labelBehavior = const Param(
    'labelBehavior',
  ); // hide, separate, inline
  final Param<double, num> fontSize = const Param(
    'fontSize',
    helper: DoubleHelper.get,
    defaultValue: 15.0,
  );
  final Param<Color, String> fillColor = const Param('fillColor');
  final Param<double, num> borderRadius = const Param(
    'borderRadius',
    helper: DoubleHelper.get,
    defaultValue: 8.0,
  );
  final Param<Color, String> borderColor = const Param(
    'borderColor',
    defaultValue: 't3',
  );
  final Param<Color, String> focusBorderColor = const Param(
    'focusBorderColor',
    defaultValue: 'primary',
  );
  final Param<bool, bool> isRequired = const Param('isRequired');
  final Param<bool, bool> searchable = const Param('searchable');
  final Param<bool, bool> multiSelect = const Param('multiSelect');
  final Param<List, List> items = const Param('items');
  final Param<Map, Map> apiForItems = const Param('apiForItems');
  final Param<String, String> itemValueKey = const Param('itemValueKey');
  final Param<String, String> itemDisplayKey = const Param('itemDisplayKey');
  final Param<dynamic, dynamic> onChangedAction = const Param(
    'onChangedAction',
  );
  final Param<String, String> uniqueId = const Param('uniqueId');
  final Param<String, String> helperText = const Param('helperText');
  final Param<double, num> helperFontSize = const Param(
    'helperFontSize',
    helper: DoubleHelper.get,
  );
  final Param<dynamic, dynamic> helperAction = const Param('helperAction');
  final Param<String, String> helperColor = const Param('helperColor');
  final Param<Map, Map> prefixWidget = const Param('prefixWidget');

  static const String componentName = 'dropdown';
  @override
  String get getComponentName => componentName;

  static const String valueKey = 'value';
  static const String displayKey = 'display';
  static const String indexKey = '_index';
  static const String fullDataKey = '_fullData';

  const MiDropdown({super.key, required super.componentConfig});

  const MiDropdown.builder(ComponentConfig componentConfig, {super.key})
    : super(componentConfig: componentConfig);

  MiDropdown.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? value,
    String? label,
    String? labelBehavior,
    double? fontSize,
    String? fillColor,
    double? borderRadius,
    String? borderColor,
    String? focusBorderColor,
    bool? isRequired,
    bool? searchable,
    bool? multiSelect,
    List? items,
    Map? apiForItems,
    String? itemValueKey,
    String? itemDisplayKey,
    dynamic onChangedAction,
    String? uniqueId,
    String? helperText,
    double? helperFontSize,
    dynamic helperAction,
    String? helperColor,
    Map? prefixWidget,
  }) : super(
         componentConfig: ComponentConfig(
           cubit: cubit,
           widgetArgs: widgetArgs,
           config: {
             "color": color,
             "width": width,
             "height": height,
             "padding": padding,
             "margin": margin,
             "alignment": alignment,
             "value": value,
             "label": label,
             "labelBehavior": labelBehavior,
             "fontSize": fontSize,
             "fillColor": fillColor,
             "borderRadius": borderRadius,
             "borderColor": borderColor,
             "focusBorderColor": focusBorderColor,
             "isRequired": isRequired,
             "searchable": searchable,
             "multiSelect": multiSelect,
             "items": items,
             "apiForItems": apiForItems,
             "itemValueKey": itemValueKey,
             "itemDisplayKey": itemDisplayKey,
             "onChangedAction": onChangedAction,
             "uniqueId": uniqueId,
             "helperText": helperText,
             "helperFontSize": helperFontSize,
             "helperAction": helperAction,
             "helperColor": helperColor,
             "prefixWidget": prefixWidget,
           },
         ),
       );

  @override
  State<MiDropdown> createState() => _MiDropdownState();
}

class _MiDropdownState extends MiWidgetState<MiDropdown> {
  PageState status = PageState.loading;
  List<Map> dropdownItems = [];
  Map? selectedItem;
  List<Map> selectedItems = [];
  List? loadedItems;

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  @override
  void didUpdateWidget(covariant MiDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    // State is reused when a conditional swaps one dropdown config for another
    // at the same position (e.g. items depend on another field) — reload items.
    if (!_deepEquals(resolveParam(widget.items), loadedItems)) {
      loadItems(clearInvalidValue: true);
    }
  }

  static bool _deepEquals(dynamic a, dynamic b) {
    if (identical(a, b)) return true;
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (int i = 0; i < a.length; i++) {
        if (!_deepEquals(a[i], b[i])) return false;
      }
      return true;
    }
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final key in a.keys) {
        if (!b.containsKey(key) || !_deepEquals(a[key], b[key])) return false;
      }
      return true;
    }
    return a == b;
  }

  Future<List<Map>?> getItemsFromApi() async {
    try {
      var resolvedApiForItems = resolveParam(widget.apiForItems);
      if (resolvedApiForItems != null) {
        resolvedApiForItems['stateKey'] = r'${response}';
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

  Future<void> loadItems({bool clearInvalidValue = false}) async {
    try {
      List<Map> finalItems = [];
      List? resolvedItems = resolveParam(widget.items);
      loadedItems = resolvedItems;
      String? resolvedItemValueKey;
      String? resolvedItemDisplayKey;
      final rawItemDisplayKey = getRawValue(widget.itemDisplayKey);
      final rawItemValueKey = getRawValue(widget.itemValueKey);
      if (rawItemDisplayKey != null && rawItemValueKey != null) {
        resolvedItemValueKey = DataUtil.extractKey(key: rawItemValueKey);
        resolvedItemDisplayKey = DataUtil.extractKey(key: rawItemDisplayKey);
      }
      if (resolvedItems != null) {
        if (resolvedItems.isNotEmpty) {
          if (resolvedItems.first is Map) {
            for (int i = 0; i < resolvedItems.length; i++) {
              final e = resolvedItems[i];
              finalItems.add({
                MiDropdown.valueKey: e[resolvedItemValueKey!],
                MiDropdown.displayKey: e[resolvedItemDisplayKey!],
                MiDropdown.indexKey: i,
                MiDropdown.fullDataKey: e,
              });
            }
          } else {
            for (int i = 0; i < resolvedItems.length; i++) {
              final e = resolvedItems[i];
              finalItems.add({
                MiDropdown.valueKey: e,
                MiDropdown.displayKey: e,
                MiDropdown.indexKey: i,
                MiDropdown.fullDataKey: e,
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
                MiDropdown.valueKey: e[resolvedItemValueKey!],
                MiDropdown.displayKey: e[resolvedItemDisplayKey!],
                MiDropdown.indexKey: i,
                MiDropdown.fullDataKey: e,
              });
            }
          } else {
            for (int i = 0; i < apiItems.length; i++) {
              final e = apiItems[i];
              finalItems.add({
                MiDropdown.valueKey: e,
                MiDropdown.displayKey: e,
                MiDropdown.indexKey: i,
                MiDropdown.fullDataKey: e,
              });
            }
          }
        } else {
          if (mounted) {
            setState(() {
              status = PageState.error;
            });
          }
          return;
        }
      }
      if (resolveParam(widget.multiSelect) != true) {
        if (!(resolveParam(widget.isRequired) ?? false) || finalItems.isEmpty) {
          // Set null value
          finalItems.insert(0, {
            MiDropdown.valueKey: null,
            MiDropdown.displayKey:
                'No ${resolveParam(widget.label) ?? 'selection'}',
            MiDropdown.fullDataKey: null,
          });
        }
      }
      if (mounted) {
        setState(() {
          dropdownItems = finalItems;
          status = PageState.success;
        });
        setSelectedItem(clearInvalidValue: clearInvalidValue);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          status = PageState.error;
        });
      }
    }
  }

  void setSelectedItem({bool clearInvalidValue = false}) {
    List<Map> itemsList = dropdownItems.map((e) => Map.from(e)).toList();
    var resolvedValue = resolveParam(widget.value);
    final rawValueKey = getRawValue(widget.value);
    final rawItemValueKey = getRawValue(widget.itemValueKey);
    if (resolveParam(widget.multiSelect) == true) {
      List<Map> selected = [];
      if ((resolvedValue as List? ?? []).isNotEmpty) {
        try {
          selected = itemsList
              .where(
                (element) =>
                    resolvedValue!.contains(element[MiDropdown.valueKey]) ||
                    resolvedValue
                        .where(
                          (e) =>
                              (e is Map) &&
                              (e[DataUtil.extractKey(
                                    key: rawItemValueKey ?? '',
                                  )] ==
                                  element[MiDropdown.valueKey]),
                        )
                        .isNotEmpty,
              )
              .toList();
        } catch (_) {}
      }
      List valueList = selected.map((e) => e[MiDropdown.valueKey]).toList();
      if (rawValueKey != null) {
        cubit?.updateData(
          key: rawValueKey,
          value: valueList,
          widgetArgs: widgetArgs,
        );
      }
      if (mounted) {
        setState(() {
          selectedItems = selected;
        });
      }
    } else {
      Map? selected;
      if (resolvedValue != null) {
        try {
          selected = itemsList.firstWhere(
            (element) => element[MiDropdown.valueKey] == resolvedValue,
          );
        } catch (_) {}
      }
      if (selected != null) {
        if (rawValueKey != null) {
          cubit?.updateData(
            key: rawValueKey,
            value: selected[MiDropdown.valueKey],
            widgetArgs: widgetArgs,
          );
        }
      } else if (clearInvalidValue &&
          resolvedValue != null &&
          rawValueKey != null) {
        // Items changed and the old value is no longer one of them.
        cubit?.updateData(
          key: rawValueKey,
          value: null,
          widgetArgs: widgetArgs,
        );
      }
      if (mounted) {
        setState(() {
          selectedItem = selected;
        });
      }
    }
  }

  Future<void> refreshItems() async {
    await loadItems();
  }

  @override
  Widget buildWidget(BuildContext context) {
    if (status != PageState.success) {
      return const SizedBox.shrink();
    }
    double resolvedFontSize = resolveParam(widget.fontSize) ?? 15;
    String resolvedLabelBehaviour =
        resolveParam(widget.labelBehavior) ?? "inline";
    double resolvedBorderRadius = resolveParam(widget.borderRadius) ?? 8;
    Color resolvedBorderColor =
        resolveParam(widget.borderColor) ??
        resolveColor('t3') ??
        resolveColor('outline') ??
        Colors.black;
    Color resolvedFocusBorderColor =
        resolveParam(widget.focusBorderColor) ??
        resolveColor('primary') ??
        resolveColor('accent') ??
        Colors.black;
    Color? resolvedFillColor = resolveParam(widget.fillColor);

    // Read the raw config without getRawValue: it casts to List, which throws for a "${...}" binding in debug builds.
    if (widget.componentConfig.config?[widget.items.key] is Map) {
      refreshItems();
    }
    if (resolveParam(widget.multiSelect) == true) {
      List valueList = selectedItems
          .map((e) => e[MiDropdown.valueKey])
          .toList();
      var resolvedValue = resolveParam(widget.value);
      if (!listEquals(valueList, resolvedValue as List? ?? [])) {
        setSelectedItem();
      }
    } else {
      if (selectedItem?[MiDropdown.valueKey] != resolveParam(widget.value)) {
        setSelectedItem();
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (resolveParam(widget.label) != null &&
            resolvedLabelBehaviour == "top")
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Row(
              children: [
                Text(
                  resolveParam(widget.label)!,
                  style: TextStyle(
                    color: resolveColor('t4'),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                !(resolveParam(widget.isRequired) ?? false)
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
        if (resolveParam(widget.multiSelect) == true)
          DropdownSearch<dynamic>.multiSelection(
            items: (filter, infiniteScrollProps) async {
              return dropdownItems;
            },
            selectedItems: selectedItems,
            compareFn: (a, b) =>
                a?[MiDropdown.valueKey] == b?[MiDropdown.valueKey],
            itemAsString: (item) => '${item[MiDropdown.displayKey]}',
            onSelected: (newValue) {
              setState(() {
                selectedItems = newValue.cast<Map>();
              });
              List valueList = newValue
                  .map((e) => e[MiDropdown.valueKey])
                  .toList();
              final rawVal = getRawValue(widget.value);
              cubit?.invokeAction(
                action: [
                  if (rawVal != null)
                    {
                      "actionType": "updateData",
                      "key": rawVal,
                      "value": valueList,
                    },
                  resolveParam(widget.onChangedAction),
                ],
                widgetArgs: widgetArgs,
              );
            },
            validator: (value) {
              if (resolveParam(widget.isRequired) ?? false) {
                if (value == null || value.isEmpty) {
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
              return dropdownItems;
            },
            selectedItem: selectedItem,
            compareFn: (a, b) =>
                a?[MiDropdown.valueKey] == b?[MiDropdown.valueKey],
            itemAsString: (item) => '${item[MiDropdown.displayKey]}',
            autoValidateMode: AutovalidateMode.onUserInteraction,
            onSelected: (newValue) async {
              final rawVal = getRawValue(widget.value);
              await cubit?.invokeAction(
                action: [
                  if (rawVal != null)
                    {
                      "actionType": "updateData",
                      "key": rawVal,
                      "value": newValue?[MiDropdown.valueKey],
                    },
                  resolveParam(widget.onChangedAction),
                ],
                widgetArgs: widgetArgs,
              );
              if (mounted) {
                setState(() {
                  selectedItem = newValue;
                });
              }
            },
            validator: (value) {
              if (resolveParam(widget.isRequired) ?? false) {
                if (value?[MiDropdown.valueKey] == null) {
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
          ),
      ],
    );
  }

  DropDownDecoratorProps getDropdownDecoratorProps(
    double resolvedFontSize,
    double resolvedBorderRadius,
    Color resolvedBorderColor,
    Color resolvedFocusBorderColor,
    Color? resolvedFillColor,
  ) {
    return DropDownDecoratorProps(
      decoration: InputDecoration(
        helper: resolveParam(widget.helperText) != null
            ? MiTooltipButton.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                helperText: resolveParam(widget.helperText),
                fontSize: resolveParam(widget.helperFontSize),
                action: resolveParam(widget.helperAction),
                color: resolveParam(widget.helperColor) ?? 't4',
              )
            : const SizedBox.shrink(),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              resolveParam(widget.label) ?? '',
              style: TextStyle(
                color: resolveColor('t4'),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            !(resolveParam(widget.isRequired) ?? false)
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
          borderSide: BorderSide(color: resolvedBorderColor, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(resolvedBorderRadius),
          borderSide: BorderSide(color: resolvedFocusBorderColor),
        ),
        filled: resolvedFillColor != null,
        fillColor: resolvedFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(resolvedBorderRadius),
        ),
      ),
    );
  }

  PopupProps<dynamic> getSingleSelectionPopupProps() {
    return PopupProps.menu(
      showSearchBox: resolveParam(widget.searchable) ?? false,
      fit: FlexFit.loose,
      itemBuilder: getRawValue(widget.prefixWidget) != null
          ? buildPopupItem
          : null,
    );
  }

  MultiSelectionPopupProps<dynamic> getMultiSelectionPopupProps() {
    return MultiSelectionPopupProps.menu(
      showSearchBox: resolveParam(widget.searchable) ?? false,
      fit: FlexFit.loose,
      itemBuilder: getRawValue(widget.prefixWidget) != null
          ? buildPopupItem
          : null,
    );
  }

  Widget buildPopupItem(
    BuildContext context,
    dynamic item,
    bool isDisabled,
    bool isSelected,
  ) {
    final displayText = '${item[MiDropdown.displayKey]}';
    final int? itemIndex = item[MiDropdown.indexKey];
    double resolvedFontSize = resolveParam(widget.fontSize) ?? 15;

    Widget label = Text(
      displayText,
      style: TextStyle(
        color: isDisabled ? resolveColor('t4')?.withOpacity(0.5) : null,
        fontSize: resolvedFontSize,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
    );

    if (getRawValue(widget.prefixWidget) != null && itemIndex != null) {
      final Map newWidgetArgs = DataUtil.updateWidgetArgs(widgetArgs, [
        'items',
        r'${[' + itemIndex.toString() + ']}',
        r'${' + MiDropdown.fullDataKey + '}',
      ]);
      final Widget? prefix = buildComponent(
        resolveParam(widget.prefixWidget, widgetArgs: newWidgetArgs),
        newWidgetArgs,
      );
      if (prefix != null) {
        label = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [prefix, const SizedBox(width: 12), label]),
        );
      }
    }

    return label;
  }
}
