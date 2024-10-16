import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';
import 'package:misrut_core/src/theme/theme.dart';

class ChatPageLayout extends PageLayout {
  final Param<Widget, Map>? header;

  const ChatPageLayout({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.bgColor,
    required this.header,
  });

  @override
  Widget buildPageLayout(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: constraints.maxHeight,
          width: constraints.maxWidth,
          child: BlocBuilder<ChatCubit, ChatState>(
            bloc: cubit as ChatCubit,
            builder: (context, state) {
              return Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      resolveParam(header) ?? const SizedBox.shrink(),
                      // const SizedBox(height: 10),
                      Flexible(
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            ListView.builder(
                              controller: (cubit as ChatCubit).scrollController,
                              reverse: false,
                              physics: const BouncingScrollPhysics(),
                              itemCount: state.messages.length,
                              padding: const EdgeInsets.only(top: 10),
                              itemBuilder: (context, index) {
                                return state.messages[index];
                              },
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: _buildScrollButton(state),
                            )
                          ],
                        ),
                      ),
                      _buildSuggestions(state),
                      _buildMessageSend(state),
                    ],
                  ),
                  // _buildPopup(state, constraints),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSuggestions(ChatState state) {
    List<Map> suggestions = resolveParam(
        Param((state.data['_SUGGESTIONS'] as List? ?? []).cast<Map>()));
    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Wrap(
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          for (Map suggestion in suggestions)
            Builder(
              builder: (context) {
                Map resolvedSuggestion = resolveParam(Param(suggestion));
                return GestureDetector(
                  onTap: () {
                    (cubit as ChatCubit?)?.selectSuggestion(
                      suggestion: resolvedSuggestion,
                      widgetArgs: widgetArgs,
                    );
                  },
                  child: Container(
                    // width: 181,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    decoration: BoxDecoration(
                      color: (resolvedSuggestion['priority'] == true)
                          ? resolveColor('accent')
                          : resolveColor('white'),
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: resolveColor('accent') ?? Colors.black,
                        width: 1.5,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 0),
                      child: Text(
                        resolvedSuggestion['text'],
                        // textWidthBasis: TextWidthBasis.parent,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: (resolvedSuggestion['priority'] == true)
                              ? resolveColor('white')
                              : resolveColor('darkAccent'),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              },
            )
        ],
      ),
    );
  }

  Widget _buildMessageSend(ChatState state) {
    var resolvedLabel = cubit?.getData(
      key: "\${_TEXT_FIELD_PROPS.label}",
      widgetArgs: null,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 10, 19, 20),
      child: Stack(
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
              borderRadius: BorderRadius.circular(90),
            ),
            child: MiTextFormField.internal(
              cubit: cubit,
              widgetArgs: widgetArgs,
              roundBorders: true,
              fillColor: 'white',
              controller: (cubit as ChatCubit).chatController,
              focusNode: (cubit as ChatCubit).focusNode,
              label: resolvedLabel,
              labelBehavior: 'hide',
            ),
          ),
          const SizedBox(width: 10),
          Container(
            alignment: Alignment.centerRight,
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () {
                (cubit as ChatCubit).handleTextInput();
              },
              child: Container(
                decoration: BoxDecoration(
                  color: resolveColor('accent'),
                  shape: BoxShape.circle,
                  // boxShadow: customBoxShadow,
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
          ),
        ],
      ),
    );
  }

  Widget _buildScrollButton(ChatState state) {
    return ListenableBuilder(
      listenable: (cubit as ChatCubit).scrollController,
      builder: (context, snapshot) {
        if ((cubit as ChatCubit)
            .scrollController
            .position
            .hasViewportDimension) {
          if ((cubit as ChatCubit).scrollController.offset ==
              (cubit as ChatCubit).scrollController.position.maxScrollExtent) {
            return const SizedBox.shrink();
          }
        }
        return Container(
          alignment: Alignment.bottomRight,
          padding: const EdgeInsets.all(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () {
              (cubit as ChatCubit).slowScrollToBottom();
            },
            child: Container(
              decoration: BoxDecoration(
                color: resolveColor('accent'),
                shape: BoxShape.circle,
                // boxShadow: customBoxShadow,
              ),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              height: 32,
              width: 32,
              child: Icon(
                Icons.keyboard_double_arrow_down_rounded,
                color: resolveColor('t2'),
              ),
            ),
          ),
        );
      },
    );
  }
}
