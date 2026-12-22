import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';

class ChatBottomBar extends MiStatelessWidget {
  final Param<Widget, dynamic> micButton =
      const Param('micButton', requiresBuild: true);
  final Param<List, List> buttons = const Param('buttons', requiresBuild: true);
  final Param<String, String> label = const Param('label');
  final Param<String, String> textFieldValue =
      const Param('textFieldValue', requiresBuild: true);
  final Param<dynamic, dynamic> pageContext = const Param('pageContext');

  static const String componentName = 'chatBottomBar';

  @override
  String get getComponentName => componentName;

  const ChatBottomBar({
    super.key,
    required super.componentConfig,
  });

  const ChatBottomBar.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  Widget _buildMessageSend() {
    var resolvedLabel = resolveParam(label) ?? 'Ask me anything, search!';
    var textValue = resolveParam(textFieldValue) ?? '';
    bool hasText = textValue.trim().isNotEmpty;

    // Properly resolve the mic button as a Widget
    Widget? micButtonWidget = resolveParam(micButton);

    return Stack(
      fit: StackFit.loose,
      children: [
        Container(
          margin: const EdgeInsets.only(right: 60),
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
        Container(
          alignment: Alignment.centerRight,
          height: 50, // Fixed height
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (!hasText && micButtonWidget != null)
                Container(
                  decoration: BoxDecoration(
                    color: resolveColor('accent'),
                    shape: BoxShape.circle,
                  ),
                  height: 50,
                  width: 50,
                  child: micButtonWidget,
                ),
              if (hasText &&
                  MiExtensionRegistry.setting('chat.botPageUrl') != null)
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () {
                    cubit?.invokeAction(
                      action: [
                        {
                          'actionType': 'navigate',
                          'navigationType': 'push',
                          'pageUrl': MiExtensionRegistry.setting('chat.botPageUrl'),
                          'refresh': true,
                          'pageArgs': {
                            'FQ': resolveParam(textFieldValue),
                            'PAGE_CONTEXT': resolveParam(pageContext),
                          },
                        }
                      ],
                      widgetArgs: widgetArgs,
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: resolveColor('secondary50'),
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
          ),
        ),
      ],
    );
  }

  Widget _buildButtons() {
    var buttons = resolveParam(this.buttons);
    if (buttons == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: buttons.cast<Widget>(),
      ),
    );
  }

  @override
  Widget buildWidget(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          decoration: BoxDecoration(
            color: resolveColor('surface'),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            border: Border.all(
              color: resolveColor('surfaceContainerHigh') ?? Colors.grey,
            ),
          ),
          child: Column(
            children: [
              _buildButtons(),
              _buildMessageSend(),
            ],
          ),
        ),
      ],
    );
  }

  // @override
  // Widget buildWidget(BuildContext context) {
  //   return IntrinsicHeight(
  //     child: MiTextFormField.internal(
  //       cubit: cubit,
  //       widgetArgs: widgetArgs,
  //       roundBorders: true,
  //       fillColor: 'white',
  //       // controller: (cubit as ChatCubit).chatController,
  //       // focusNode: (cubit as ChatCubit).focusNode,
  //       label: '',
  //       labelBehavior: 'hide',
  //     ),
  //   );
  // }
}
