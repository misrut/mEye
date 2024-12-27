import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListPage.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheet.dart';

class MiSelectFromListBottomSheet extends IMiBottomSheet {
  final ParamDeprecated<List, List>? selectedItems;
  final ParamDeprecated<String, String>? pageTitle;
  final ParamDeprecated<String, String>? pageItemName;
  final ParamDeprecated<Map, Map>? pageItemsApi;
  final ParamDeprecated<String, String>? pageItemsId;
  final ParamDeprecated<String, String>? pageItemsQuantity;
  final ParamDeprecated<List, List>? pageItemSearchProps;
  final ParamDeprecated<String, String>? pageSearchLabel;
  final ParamDeprecated<String, String>? pageItemCardLine1;
  final ParamDeprecated<String, String>? pageItemCardLine2;
  final ParamDeprecated<Map, Map>? pageSaveApi;
  final ParamDeprecated<Map, Map>? pagePopAction;
  final ParamDeprecated<Widget, Map>? button;
  final ParamDeprecated<bool, bool>? isRequired;

  const MiSelectFromListBottomSheet({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.selectedItems,
    required this.pageTitle,
    required this.pageItemName,
    required this.pageItemsApi,
    required this.pageItemsId,
    required this.pageItemsQuantity,
    required this.pageItemSearchProps,
    required this.pageSearchLabel,
    required this.pageItemCardLine1,
    required this.pageItemCardLine2,
    required this.pageSaveApi,
    required this.pagePopAction,
    required this.button,
    required this.isRequired,
    required super.childComponent,
  });

  MiSelectFromListBottomSheet.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? childComponent,
    String? listKey,
    bool? searchable,
    double? spacing,
    String? emptyDisplayText,
    String? layoutConfig,
    String? selectedItems,
    String? pageTitle,
    String? pageItemName,
    Map? pageItemsApi,
    String? pageItemsId,
    String? pageItemsQuantity,
    List? pageItemSearchProps,
    String? pageSearchLabel,
    String? pageItemCardLine1,
    String? pageItemCardLine2,
    Map? pageSaveApi,
    Map? pagePopAction,
    Widget? button,
    bool? isRequired,
  })  : selectedItems = ParamDeprecated(selectedItems),
        pageTitle = ParamDeprecated(pageTitle),
        pageItemName = ParamDeprecated(pageItemName),
        pageItemsApi = ParamDeprecated(pageItemsApi),
        pageItemsId = ParamDeprecated(pageItemsId),
        pageItemsQuantity = ParamDeprecated(pageItemsQuantity),
        pageItemSearchProps = ParamDeprecated(pageItemSearchProps),
        pageSearchLabel = ParamDeprecated(pageSearchLabel),
        pageItemCardLine1 = ParamDeprecated(pageItemCardLine1),
        pageItemCardLine2 = ParamDeprecated(pageItemCardLine2),
        pageSaveApi = ParamDeprecated(pageSaveApi),
        pagePopAction = ParamDeprecated(pagePopAction),
        button = ParamDeprecated(button),
        isRequired = ParamDeprecated(isRequired),
        super(
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          childComponent: ParamDeprecated(childComponent),
        );

  @override
  Widget buildWidget(BuildContext context) {
    return Container(
      height: resolveParam(height) ?? 300,
      width: resolveParam(width) ?? double.infinity,
      padding:
          resolveParam(padding) ?? const EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        color: resolveParam(color) ?? resolveColor('bgColor'),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: MiSelectFromListPage(pageArgs: {
        "selectedItems": resolveParam(selectedItems),
        "pageTitle": resolveParam(pageTitle),
        "pageItemName": resolveParam(pageItemName),
        "pageItemsApi": pageItemsApi?.value,
        "pageItemsId": pageItemsId?.value,
        "pageItemsQuantity": null,
        "pageItemSearchProps": pageItemSearchProps?.value,
        "pageSearchLabel": pageSearchLabel?.value,
        "pageItemCardLine1": pageItemCardLine1?.value,
        "pageItemCardLine2": pageItemCardLine2?.value,
        "pageSaveApi": pageSaveApi,
      }),
    );
  }
}
