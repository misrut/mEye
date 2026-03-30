import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';

class MiPopup extends MiStatelessWidgetDeprecated {
  final Map? config;

  const MiPopup({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    required this.config,
  });

  @override
  Widget buildWidget(BuildContext context) {
    Map resolvedConfig = config ?? {};
    if (resolvedConfig['cancelButtonAction'] is String) {
      resolvedConfig['cancelButtonAction'] = [
        resolvedConfig['cancelButtonAction'],
        {
          "actionType": "hidePopup",
        },
      ];
    } else if (resolvedConfig['cancelButtonAction'] == null &&
        resolvedConfig['required'] != true) {
      resolvedConfig['cancelButtonAction'] = {
        "actionType": "hidePopup",
      };
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () {
            cubit?.invokeAction(
              action: resolvedConfig['cancelButtonAction'],
              widgetArgs: widgetArgs,
            );
          },
          child: Container(
            height: constraints.maxHeight,
            width: constraints.maxWidth,
            color: Colors.black.withOpacity(0.35),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  // height: 178,
                  width: (kIsWeb) ? 414 : null,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: resolveColor("bgColor"),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: buildPopupBody(resolvedConfig),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildPopupBody(Map<dynamic, dynamic> resolvedConfig) {
    String? title = resolveParam(ParamDeprecated(resolvedConfig['title']));
    String? bodyText = resolveParam(ParamDeprecated(resolvedConfig['bodyText']));
    dynamic textField = resolveParam(ParamDeprecated(resolvedConfig['textField']));
    return Form(
      key: cubit?.formKeySecondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                title,
                style: TextStyle(
                  color: resolveColor("t1"),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (bodyText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                bodyText,
                style: TextStyle(
                  color: resolveColor("t4"),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          if (textField is Map)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8),
              child: MiTextFormField.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                label: textField['label'],
                labelBehavior: textField['labelBehavior'],
                fontSize: textField['fontSize'],
                value: textField['value'],
                valueType: textField['valueType'],
                fillColor: textField['fillColor'],
                roundBorders: textField['roundBorders'],
                borderRadius: textField['borderRadius'],
                borderColor: textField['borderColor'],
                focusBorderColor: textField['focusBorderColor'],
                isRequired: textField['isRequired'],
                validationRegex: textField['validationRegex'],
                validationMessage: textField['validationMessage'],
                onChangedAction: textField['onChangedAction'],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              if (resolvedConfig['cancelButtonAction'] != null)
                _buildActionButton(
                  text: resolvedConfig['cancelButtonLabel'] ?? "Cancel",
                  buttonColor: (resolvedConfig['cancelButtonColor'] != null)
                      ? resolveColor(resolvedConfig['cancelButtonColor'])
                      : resolveColor("red"),
                  borderColor: (resolvedConfig['cancelButtonBorderColor'] != null)
                      ? resolveColor(resolvedConfig['cancelButtonBorderColor'])
                      : null,
                  labelColor: (resolvedConfig['cancelButtonLabelColor'] != null)
                      ? resolveColor(resolvedConfig['cancelButtonLabelColor'])
                      : null,
                  onTap: () {
                    cubit?.invokeAction(
                      action: [
                        resolvedConfig['cancelButtonAction'],
                        {
                          "actionType": "hidePopup",
                        },
                      ],
                      widgetArgs: widgetArgs,
                    );
                  },
                ),
              if (resolvedConfig['saveButtonAction'] != null)
                _buildActionButton(
                  text: resolvedConfig['saveButtonLabel'],
                  buttonColor: (resolvedConfig['saveButtonColor'] != null)
                      ? resolveColor(resolvedConfig['saveButtonColor'])
                      : resolveColor("accent"),
                  borderColor: (resolvedConfig['saveButtonBorderColor'] != null)
                      ? resolveColor(resolvedConfig['saveButtonBorderColor'])
                      : null,
                  labelColor: (resolvedConfig['saveButtonLabelColor'] != null)
                      ? resolveColor(resolvedConfig['saveButtonLabelColor'])
                      : null,
                  onTap: () {
                    if (!(cubit?.formKeySecondary.currentState!.validate() ??
                        true)) {
                      return;
                    }
                    cubit?.invokeAction(
                      action: [
                        resolvedConfig['saveButtonAction'],
                        {
                          "actionType": "hidePopup",
                        },
                      ],
                      widgetArgs: widgetArgs,
                    );
                  },
                ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String text,
    required Color? buttonColor,
    Color? borderColor,
    Color? labelColor,
    required Function() onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          color: buttonColor,
          border: borderColor != null
              ? Border.all(
                  width: 1,
                  color: borderColor,
                )
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: labelColor ?? resolveColor("white"),
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
