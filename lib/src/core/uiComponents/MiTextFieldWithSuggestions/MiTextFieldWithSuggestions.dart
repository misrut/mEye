import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';

class MiTextFieldWithSuggestions extends MiStatelessWidget {
  final Param<List, List> suggestions = const Param('suggestions');
  final Param<Widget, Widget> micButton =
      const Param('micButton', requiresBuild: true);
  final Param<String, String> textFieldValue = const Param('textFieldValue');
  final Param<String, String> label = const Param('label');

  static String get componentName => 'textFieldWithSuggestions';

  @override
  String get getComponentName => componentName;

  const MiTextFieldWithSuggestions({
    super.key,
    required super.componentConfig,
  });

  MiTextFieldWithSuggestions.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    List? suggestions,
    Widget? micButton,
    String? textFieldValue,
    String? label,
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
            "suggestions": suggestions,
            "micButton": micButton,
            "textFieldValue": textFieldValue,
            "label": label,
          },
        ));

  const MiTextFieldWithSuggestions.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  Widget _buildMessageSend() {
    var micButton = resolveParam(this.micButton);
    String currentText = resolveParam(textFieldValue) ?? "";
    bool isTextEmpty = currentText.isEmpty;
    var resolvedLabel = resolveParam(label) ?? 'Ask me anything, search!';
    return Row(
      children: [
        // Text field with decoration, expands to fill available space
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: CustomTheme.cardShadow,
                  blurRadius: 15,
                  offset: const Offset(4, 4),
                ),
              ],
              color: resolveColor('white'),
              borderRadius: BorderRadius.circular(8),
            ),
            child: MiTextFormField.internal(
              cubit: cubit,
              widgetArgs: widgetArgs,
              borderRadius: 8,
              fillColor: 'white',
              value: getRawValue(textFieldValue),
              label: resolvedLabel,
              labelBehavior: 'hide',
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Mic or Send button
        isTextEmpty
            ? (micButton != null
                ? Container(
                    decoration: BoxDecoration(
                      color: resolveColor('accent'),
                      shape: BoxShape.circle,
                    ),
                    height: 50,
                    width: 50,
                    alignment: Alignment.center,
                    child: micButton,
                  )
                : const SizedBox.shrink())
            : InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () {
                  cubit?.invokeAction(
                    action: [
                      {
                        'actionType': 'navigate',
                        'navigationType': 'push',
                        'pageUrl': '/chatbot',
                        'pageArgs': {
                          'FQ': resolveParam(textFieldValue),
                        },
                      }
                    ],
                    widgetArgs: widgetArgs,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: resolveColor('accent'),
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  height: 50,
                  width: 50,
                  child: Icon(
                    Icons.send,
                    color: resolveColor('t2'),
                  ),
                ),
              ),
      ],
    );
  }

  @override
  Widget buildWidget(BuildContext context) {
    var resolvedSuggestions = resolveParam(suggestions);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildMessageSend(),
        const SizedBox(height: 22),
        if (resolvedSuggestions != null)
          MiRow.internal(
            cubit: cubit,
            widgetArgs: widgetArgs,
            alignment: "center",
            spacing: 12,
            runSpacing: 12,
            wrap: true,
            mainAxisAlignment: "center",
            children: [
              for (var suggestion in resolvedSuggestions)
                GestureDetector(
                  onTap: () {
                    cubit?.invokeAction(
                      action: [
                        {
                          'actionType': 'navigate',
                          'navigationType': 'push',
                          'pageUrl': '/chatbot',
                          'pageArgs': {
                            'FQ': suggestion['label'],
                          },
                        }
                      ],
                      widgetArgs: widgetArgs,
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: Colors.pink,
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: MiText.builder(
                      ComponentConfig(
                        cubit: cubit,
                        widgetArgs: widgetArgs,
                        config: {
                          "text": suggestion['label'],
                          "style": "labelLarge",
                        },
                      ),
                    ),
                  ),
                ),
            ],
          )
      ],
    );
  }
}
