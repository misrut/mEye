import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListPage.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheet.dart';

class MiSelectFromListBottomSheet extends IMiBottomSheet {
  final Param<List, List>? selectedItems;
  final Param<String, String>? pageTitle;
  final Param<String, String>? pageItemName;
  final Param<Map, Map>? pageItemsApi;
  final Param<String, String>? pageItemsId;
  final Param<String, String>? pageItemsQuantity;
  final Param<List, List>? pageItemSearchProps;
  final Param<String, String>? pageSearchLabel;
  final Param<String, String>? pageItemCardLine1;
  final Param<String, String>? pageItemCardLine2;
  final Param<Map, Map>? pageSaveApi;
  final Param<Map, Map>? pagePopAction;
  final Param<Widget, Map>? button;
  final Param<bool, bool>? isRequired;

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
    Map<String, dynamic>? childComponent,
    String? listKey,
    bool? searchable,
    double? spacing,
    MiFactory? miFactory,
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
  })  : selectedItems = Param(selectedItems),
        pageTitle = Param(pageTitle),
        pageItemName = Param(pageItemName),
        pageItemsApi = Param(pageItemsApi),
        pageItemsId = Param(pageItemsId),
        pageItemsQuantity = Param(pageItemsQuantity),
        pageItemSearchProps = Param(pageItemSearchProps),
        pageSearchLabel = Param(pageSearchLabel),
        pageItemCardLine1 = Param(pageItemCardLine1),
        pageItemCardLine2 = Param(pageItemCardLine2),
        pageSaveApi = Param(pageSaveApi),
        pagePopAction = Param(pagePopAction),
        button = Param(button),
        isRequired = Param(isRequired),
        super(
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          childComponent: Param(childComponent),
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
