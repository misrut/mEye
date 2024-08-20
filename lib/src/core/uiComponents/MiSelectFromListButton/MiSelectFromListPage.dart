import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MiPage/MiPage.dart';
import 'package:misrut_core/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListCubit.dart';

class MiSelectFromListPage extends StatefulWidget {
  static const String name = 'select-from-list';
  static const String path = '/$name';

  final Map<String, dynamic>? pageArgs;

  const MiSelectFromListPage({
    super.key,
    required this.pageArgs,
  });

  @override
  State<MiSelectFromListPage> createState() => _MiSelectFromListPageState();
}

class _MiSelectFromListPageState extends State<MiSelectFromListPage> {
  late MiSelectFromListCubit cubit;
  late Map pageJson;

  @override
  void initState() {
    super.initState();
    cubit = MiSelectFromListCubit(context: context);
    pageJson = {
      "component": "defaultPageLayout",
      "header": {
        "component": "header",
        "title": widget.pageArgs?["pageTitle"],
        "leading": {"component": "backButton"}
      },
      "layoutConfig": "1",
      "body": [
        {
          "component": "searchField",
          "listKey": "\${itemResponse.ITEMS}",
          "label": widget.pageArgs?["pageSearchLabel"],
          "showLabel": false,
          "props": widget.pageArgs?["pageItemSearchProps"]
        },
        {
          "component": "button",
          "type": "filled",
          "label": "Save",
          "icon": "check",
          "large": true,
          "actionName": "save"
        },
        {
          "component": "text",
          "text": "\${selectedItemsLength} \${pageItemName}(s) selected"
        },
        {
          "component": "listView",
          "listKey": "\${itemResponse.ITEMS}",
          "searchable": true,
          "childComponent": (widget.pageArgs?["pageItemsQuantity"] == null)
              ? {
                  "component": "smallCard",
                  "actionName": "selectItem",
                  "actionArgs": "\${USER_ID}",
                  "line1": widget.pageArgs?["pageItemCardLine1"],
                  "line2": widget.pageArgs?["pageItemCardLine2"],
                  "button1": {
                    "component": "checkbox",
                    "value": "\${selected}",
                    "actionName": "updateLength"
                  },
                  "borderWidth": {
                    "condition": ["equalsTo", "\${selected}", true],
                    "true": 1,
                  }
                }
              : {
                  "component": "smallCard",
                  "actionArgs": "\${USER_ID}",
                  "line1": widget.pageArgs?["pageItemCardLine1"],
                  "line2": widget.pageArgs?["pageItemCardLine2"],
                  "button1": {
                    "component": "quantityButton",
                    "quantityKey": widget.pageArgs?["pageItemsQuantity"],
                    "onIncrement": {
                      "condition": ["notEqualsTo", "\${selected}", true],
                      "true": "selectItem",
                    },
                    "onDecrement": {
                      "condition": [
                        "equalsTo",
                        widget.pageArgs?["pageItemsQuantity"],
                        1
                      ],
                      "true": "selectItem",
                    },
                  },
                  "borderWidth": {
                    "condition": ["equalsTo", "\${selected}", true],
                    "true": 1,
                  }
                }
        }
      ]
    };
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> updatedPageArgs = Map.from(widget.pageArgs ?? {});
    updatedPageArgs['json'] = jsonEncode(pageJson);
    return MiPage<MiSelectFromListCubit, MiState>(
      cubit: cubit,
      pageArgs: updatedPageArgs,
    );
  }
}
