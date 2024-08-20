import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';

class MiImagePickerTagPage extends StatelessWidget {
  static const String name = 'image-picker-tag';
  static const String path = '/$name';

  final Map<String, dynamic>? pageArgs;

  const MiImagePickerTagPage({
    super.key,
    this.pageArgs,
  });

  @override
  Widget build(BuildContext context) {
    var uiConfig = {
      "component": "defaultPageLayout",
      "header": {
        "component": "header",
        "title": pageArgs?['imageTaggingLabel'] ?? "Add Tag",
        "leading": {"component": "backButton"}
      },
      "actions": {
        "init": [
          {
            "actionType": "updateData",
            "key": "\${TAG}",
            "value": pageArgs?['tag'],
          }
        ],
        "save": [
          {
            "actionType": "validateForm"
          },
          {
            "actionType": "navigate",
            "navigationType": "pop",
            "popArgs": {
              "TAG": "\${TAG}"
            }
          }
        ]
      },
      "body": [
        {
          "component": "textField",
          "label": pageArgs?['imageTaggingTextFieldLabel'] ?? "Tag",
          "value": "\${TAG}",
          "isRequired": true
        },
        {
          "component": "button",
          "type": "filled",
          "color": "accent",
          "label": "Save",
          "icon": "check",
          "large": true,
          "actionName": "save"
        }
      ]
    };
    return GLPage(
      pageArgs: pageArgs,
      uiConfig: jsonEncode(uiConfig),
    );
  }
}
