import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';

class MiReorderListPage extends StatelessWidget {
  static const String name = 'reorder-list';
  static const String path = '/$name';

  final Map<String, dynamic>? pageArgs;

  const MiReorderListPage({
    super.key,
    this.pageArgs,
  });

  @override
  Widget build(BuildContext context) {
    var uiConfig = {
      "component": "defaultPageLayout",
      "header": {
        "component": "header",
        "title": pageArgs?["pageTitle"],
        "leading": {"component": "backButton"}
      },
      "actions": {
        "init": [
          pageArgs?["pageItemsApi"],
        ],
        "save": [
          pageArgs?["pageSaveApi"],
          {
            "actionType": "navigate",
            "navigationType": "pop",
          }
        ]
      },
      "body": [
        {
          "condition": ["isNotNull", pageArgs?["reorderListKey"]],
          "true": {
            "component": "button",
            "type": "filled",
            "color": "accent",
            "label": "Save",
            "icon": "check",
            "large": true,
            "actionName": "save",
          },
          "false": {
            "component": "button",
            "type": "filled",
            "color": "t3",
            "label": "Save",
            "icon": "check",
            "large": true,
            "actionName": null
          },
        },
        {
          "component": "reorderListView",
          "listKey": pageArgs?["reorderListKey"],
          "pageItemCardLine1": pageArgs?["pageItemCardLine1"],
          "pageItemCardLine2": pageArgs?["pageItemCardLine2"],
        },
      ]
    };
    return GLPage(
      pageArgs: pageArgs,
      uiConfig: jsonEncode(uiConfig),
    );
  }
}
