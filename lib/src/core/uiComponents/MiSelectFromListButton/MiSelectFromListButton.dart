import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListPage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiSelectFromListButton extends MiStatelessWidget {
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

  const MiSelectFromListButton({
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
  });

  void onTap(BuildContext context) async {
    Map<String, dynamic>? resolvedPageSaveApi;
    if (pageSaveApi?.value != null) {
      resolvedPageSaveApi = (DataUtil.resolveValue(
        value: pageSaveApi?.value,
        data: cubit!.state.data,
        extraArgs: widgetArgs,
        context: cubit!.context,
      ) as Map?)
          ?.cast<String, dynamic>();
    }
    var resolvedPageItemsQuantity = resolveParam(pageItemsQuantity);
    var updatedList = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MiSelectFromListPage(
          pageArgs: {
            "selectedItems": resolveParam(selectedItems),
            "pageTitle": resolveParam(pageTitle),
            "pageItemName": resolveParam(pageItemName),
            "pageItemsApi": pageItemsApi?.value,
            "pageItemsId": pageItemsId?.value,
            "pageItemsQuantity": resolvedPageItemsQuantity == null
                ? null
                : "\${$resolvedPageItemsQuantity}",
            "pageItemSearchProps": pageItemSearchProps?.value,
            "pageSearchLabel": pageSearchLabel?.value,
            "pageItemCardLine1": pageItemCardLine1?.value,
            "pageItemCardLine2": pageItemCardLine2?.value,
            "pageSaveApi": resolvedPageSaveApi,
          },
        ),
      ),
    );
    if (resolvedPageSaveApi != null) {
      cubit?.invokeAction(action: "refresh", widgetArgs: widgetArgs);
    } else if (updatedList is List) {
      Map<String, dynamic>? resolvedPagePopAction;
      if (pagePopAction?.value != null) {
        resolvedPagePopAction = (resolve(
          pagePopAction?.value,
          widgetArgs: widgetArgs,
        ) as Map?)
            ?.cast<String, dynamic>();
      }
      if (pagePopAction?.value != null) {
        cubit?.invokeAction(action: [
          {
            "actionType": "updateData",
            "key": "${selectedItems?.value}",
            "value": updatedList.cast<Map<String, dynamic>>(),
          },
          resolvedPagePopAction,
        ], widgetArgs: widgetArgs);
      } else {
        cubit?.invokeAction(action: [
          {
            "actionType": "updateData",
            "key": "${selectedItems?.value}",
            "value": updatedList.cast<Map<String, dynamic>>(),
          },
        ], widgetArgs: widgetArgs);
      }
    }
  }

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit!.stream,
      builder: (context, snapshot) {
        var resolvedButton = resolveParam(button);
        if (resolvedButton != null) {
          return GestureDetector(
            onTap: () => onTap(context),
            child: resolvedButton,
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Row(
                children: [
                  Text(
                    resolveParam(pageItemName)!,
                    style: TextStyle(
                      color: resolveColor('t4'),
                      fontSize: 14,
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
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => onTap(context),
              child: resolvedButton ??
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: resolveColor('t3') ?? Colors.grey),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 18),
                    child: Row(
                      children: [
                        Text(
                          '${resolveParam(selectedItems)?.length ?? 0} ${resolveParam(pageItemName)}(s) selected',
                          style: TextStyle(
                            fontSize: 16,
                            color: resolveColor('t1'),
                          ),
                        ),
                        // const Spacer(),
                      ],
                    ),
                  ),
            ),
          ],
        );
      },
    );
  }
}
