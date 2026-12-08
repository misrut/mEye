import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListPage.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiSelectFromListButton extends MiStatelessWidgetDeprecated {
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
  final ParamDeprecated<List, List>? itemList;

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
    required this.itemList,
  });

  void onTap(BuildContext context) async {
    Map? resolvedPageSaveApi;
    if (pageSaveApi?.value != null) {
      resolvedPageSaveApi = (DataUtil.resolveValue(
        value: pageSaveApi?.value,
        data: cubit!.state.data,
        extraArgs: widgetArgs,
        context: cubit!.context,
      ) as Map?);
    }
    var resolvedPageItemsQuantity = resolveParam(pageItemsQuantity);
    // Pushed through go_router (not a raw Navigator route) so the page has a
    // GoRouterState above it; a raw route made GoRouterState.of loop forever in
    // the permanent sidebar (MiDrawer.buildTile). The route is registered in MiRouter.
    var updatedList = await GoRouter.of(context).push<Object?>(
      MiSelectFromListPage.path,
      extra: {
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
        "itemList": resolveParam(itemList),
      },
    );
    if (resolvedPageSaveApi != null) {
      cubit?.invokeAction(action: "refresh", widgetArgs: widgetArgs);
    } else if (updatedList is List) {
      Map? resolvedPagePopAction;
      if (pagePopAction?.value != null) {
        resolvedPagePopAction = (resolve(
          pagePopAction?.value,
          widgetArgs: widgetArgs,
        ) as Map?);
      }
      if (pagePopAction?.value != null) {
        cubit?.invokeAction(action: [
          {
            "actionType": "updateData",
            "key": "${selectedItems?.value}",
            "value": updatedList.cast<Map>(),
          },
          resolvedPagePopAction,
        ], widgetArgs: widgetArgs);
      } else {
        cubit?.invokeAction(action: [
          {
            "actionType": "updateData",
            "key": "${selectedItems?.value}",
            "value": updatedList.cast<Map>(),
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
                        horizontal: 22, vertical: 0),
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
