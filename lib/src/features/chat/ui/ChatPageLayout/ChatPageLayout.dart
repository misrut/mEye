import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';
import 'package:misrut_core/src/features/slivers/MiSliverAppBar/MiSliverAppBar.dart';
import 'package:misrut_core/src/theme/theme.dart';

class ChatPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<Map, Map> progressBarConfig = const Param('progressBarConfig');
  final Param<Widget, Map> sidebar =
      const Param('sidebar', requiresBuild: true);
  final Param<Widget, Map> micButton =
      const Param('micButton', requiresBuild: true);

  @override
  Param<Color, String> get bgColor =>
      const Param('bgColor', defaultValue: "white");

  static const String componentName = 'chatPageLayout';
  static const String typeValue = 'chat';

  @override
  String get getComponentName => componentName;

  const ChatPageLayout({
    super.key,
    required super.componentConfig,
  });

  const ChatPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  // @override
  // bool get listenToStateChanges => false;

  @override
  List<double> get visualBreakpoints => [600, 768];

  @override
  double getPageBodyWidth(double maxWidth) {
    double pageBodyWidth = maxWidth;
    for (int i = visualBreakpoints.length - 1; i >= 0; i--) {
      double breakpoint = visualBreakpoints[i];
      if (maxWidth > breakpoint) {
        pageBodyWidth = breakpoint;
        break;
      }
    }
    return pageBodyWidth;
  }

  // @override
  // Widget responsiveWrapper(BuildContext context, Widget page) {
  //   var resolvedSidebar = resolveParam(sidebar);
  //   if (resolvedSidebar == null) {
  //     return page;
  //   }
  //   return ResponsiveBuilder(
  //     builder: (context, constraints, layout) {
  //       if (layout == LayoutType.compact || layout == LayoutType.medium) {
  //         return page;
  //       } else {
  //         return Row(
  //           children: [
  //             resolvedSidebar,
  //             Flexible(
  //               child: page,
  //             ),
  //           ],
  //         );
  //       }
  //     },
  //   );
  // }

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    var header = resolveParam(this.header);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: Column(
            children: [
              if (header is! MiSliverAppBar && header != null) header,
              Flexible(
                child: page,
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget buildSidebar2(BuildContext context) {
  //   // var resolvedImageUrl = resolveParam(imageUrl);
  //   // var resolvedTitle = resolveParam(title);
  //   // var resolvedTiles = resolveParam(tiles);
  //   // var resolvedButtons = resolveParam(buttons);
  //   // var resolvedBottomTile = resolveParam(bottomTile);
  //   // var resolvedFooter = resolveParam(footer);
  //   var resolvedImageUrl = null;
  //   var resolvedTitle = "Test Title";
  //   var resolvedTiles = resolveComponent(
  //       resolve(componentConfig.config?['sidebar2']?['tiles']));
  //   var resolvedButtons =
  //       resolve(componentConfig.config?['sidebar2']?['buttons']);
  //   var resolvedBottomTile = null;
  //   var resolvedFooter = null;
  //   return Container(
  //     color: resolveColor('primary98'),
  //     width: 344,
  //     height: MediaQuery.of(context).size.height,
  //     padding: const EdgeInsets.all(16),
  //     child: SingleChildScrollView(
  //       child: Column(
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.start,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const SizedBox(width: 20),
  //               resolvedImageUrl == null
  //                   ? const SizedBox.shrink()
  //                   : SizedBox(
  //                       height: 52,
  //                       width: 52,
  //                       child: MiNetworkImage.internal(
  //                         imageUrl: resolvedImageUrl,
  //                       ),
  //                     ),
  //               const Spacer(),
  //               GestureDetector(
  //                 onTap: () {},
  //                 child: MiButton.internal(
  //                   cubit: cubit,
  //                   widgetArgs: widgetArgs,
  //                   icon: "material-symbols:left-panel-open-rounded",
  //                   type: "text",
  //                   color: "primary",
  //                 ),
  //               ),
  //             ],
  //           ),
  //           if (resolvedTiles is Widget) resolvedTiles
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget buildSidebar(BuildContext context) {
  //   // var resolvedImageUrl = resolveParam(imageUrl);
  //   // var resolvedTitle = resolveParam(title);
  //   // var resolvedTiles = resolveParam(tiles);
  //   // var resolvedButtons = resolveParam(buttons);
  //   // var resolvedBottomTile = resolveParam(bottomTile);
  //   // var resolvedFooter = resolveParam(footer);
  //   var resolvedImageUrl = null;
  //   var resolvedTitle = "Test Title";
  //   var resolvedTiles =
  //       resolveComponent(resolve(componentConfig.config?['sidebar']?['tiles']));
  //   var resolvedButtons =
  //       resolve(componentConfig.config?['sidebar']?['buttons']);
  //   var resolvedBottomTile = null;
  //   var resolvedFooter = null;
  //   return Container(
  //     color: resolveColor('primary98'),
  //     width: 344,
  //     height: MediaQuery.of(context).size.height,
  //     padding: const EdgeInsets.all(16),
  //     child: SingleChildScrollView(
  //       child: Column(
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.start,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const SizedBox(width: 20),
  //               resolvedImageUrl == null
  //                   ? const SizedBox.shrink()
  //                   : SizedBox(
  //                       height: 52,
  //                       width: 52,
  //                       child: MiNetworkImage.internal(
  //                         imageUrl: resolvedImageUrl,
  //                       ),
  //                     ),
  //               const Spacer(),
  //               GestureDetector(
  //                 onTap: () {},
  //                 child: MiButton.internal(
  //                   cubit: cubit,
  //                   widgetArgs: widgetArgs,
  //                   icon: "material-symbols:left-panel-open-rounded",
  //                   type: "text",
  //                   color: "primary",
  //                 ),
  //               ),
  //             ],
  //           ),
  //           if (resolvedTiles is Widget) resolvedTiles
  //         ],
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget buildPageLayout(BuildContext context) {
    var header = resolveParam(this.header);
    var progressBarConfig = resolveParam(this.progressBarConfig);
    return LayoutBuilder(
      builder: (context, constraints) {
        // if ((cubit as ChatCubit).seenOffset != 0) {
        //   WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        //     (cubit as ChatCubit).scrollToBottom();
        //   });
        // }
        return Container(
          color: resolveParam(bgColor.copyWith(defaultValue: "white")),
          height: constraints.maxHeight,
          width: constraints.maxWidth,
          child: BlocBuilder<ChatCubit, ChatState>(
            bloc: cubit as ChatCubit,
            builder: (context, state) {
              return Column(
                children: [
                  if (header is! MiSliverAppBar && header != null)
                    Column(
                      children: [
                        // header,
                        if (progressBarConfig != null)
                          buildProgressBar(constraints),
                      ],
                    ),
                  Flexible(
                    child: Stack(
                      children: [
                        CustomScrollView(
                          controller: (cubit as ChatCubit).scrollController,
                          slivers: [
                            if (header is MiSliverAppBar) header,
                            if (header is MiSliverAppBar &&
                                progressBarConfig != null)
                              SliverToBoxAdapter(
                                child: buildProgressBar(constraints),
                              ),
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 12),
                            ),
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => state.messages[index],
                                childCount: state.messages.length,
                              ),
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: _buildScrollButton(state),
                        ),
                      ],
                    ),
                  ),
                  _buildSuggestions(state),
                  _buildMessageSend(state),
                ],
              );
            },
          ),
        );
      },
    );
  }

  int getCurrentPointIndex(List progressPoints) {
    for (int i = 0; i < progressPoints.length; i++) {
      Map condition = {
        "condition": progressPoints[i]['progressCondition'],
        "true": true,
        "false": false,
      };
      if (resolve(condition) == false) {
        return i;
      }
    }
    return progressPoints.length;
  }

  Widget buildProgressBar(BoxConstraints constraints) {
    Map config = resolveParam(progressBarConfig)!;
    List progressPoints = config['progressPoints'] ?? [];
    if (progressPoints.isEmpty || progressPoints.length == 1) {
      return const SizedBox.shrink();
    }
    int currentPointIndex = getCurrentPointIndex(progressPoints);
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      width: constraints.maxWidth,
      decoration: BoxDecoration(
        color: resolveColor('white'),
        border: Border(
          bottom: BorderSide(
            color: resolveColor('surfaceContainer') ?? Colors.black,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (int i = 0; i < progressPoints.length; i++)
                Flexible(
                  child: Align(
                    alignment: i == 0
                        ? Alignment.centerLeft
                        : i == progressPoints.length - 1
                            ? Alignment.centerRight
                            : Alignment.center,
                    child: MiText.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      text: resolve(progressPoints[i]['label']),
                      style: 'bodyMedium',
                      color: i < currentPointIndex
                          ? 'tertiary'
                          : i == currentPointIndex
                              ? 'tertiary'
                              : 'outline',
                    ),
                  ),
                ),
            ],
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  Flexible(
                    flex: currentPointIndex,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: resolveColor('tertiary'),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: resolveColor('tertiary') ?? Colors.black,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    flex: progressPoints.length - currentPointIndex - 1,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: resolveColor('onSecondary'),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: resolveColor('outline') ?? Colors.black,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  for (int i = 0; i < progressPoints.length; i++)
                    Flexible(
                      child: Align(
                        alignment: i == 0
                            ? Alignment.centerLeft
                            : i == progressPoints.length - 1
                                ? Alignment.centerRight
                                : Alignment.center,
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            color: resolveColor(i < currentPointIndex
                                ? 'tertiary'
                                : i == currentPointIndex
                                    ? 'onSecondary'
                                    : 'neutral90'),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: resolveColor(i < currentPointIndex
                                      ? 'tertiary'
                                      : i == currentPointIndex
                                          ? 'tertiary'
                                          : 'neutral90') ??
                                  Colors.black,
                              width: 1,
                            ),
                          ),
                          child: MiIcon.builder(ComponentConfig(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              config: {
                                "icon": progressPoints[i]['icon'],
                                "color": i < currentPointIndex
                                    ? 'onSecondary'
                                    : i == currentPointIndex
                                        ? 'tertiary'
                                        : 'outline',
                                "size": 16,
                              })),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(ChatState state) {
    List<Map?> suggestions =
        resolve((state.data['_SUGGESTIONS'] as List? ?? []).cast<Map?>());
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
          for (Map? suggestion in suggestions)
            if (resolve(suggestion) != null)
              Builder(
                builder: (context) {
                  Map resolvedSuggestion = resolve(suggestion);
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
                            ? resolveColor('tertiary')
                            : resolveColor('white'),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: resolveColor('tertiary') ?? Colors.black,
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 0),
                        child: MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text: resolvedSuggestion['text'],
                          // textWidthBasis: TextWidthBasis.parent,
                          style: 'bodyMedium',
                          color: (resolvedSuggestion['priority'] == true)
                              ? 'white'
                              : 'tertiary',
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
    var micButton = resolveParam(this.micButton);
    var micMargin;
    if (micButton != null) micMargin = const EdgeInsets.only(right: 110);
    var resolvedLabel = cubit?.getData(
      key: "\${_TEXT_FIELD_PROPS.label}",
      widgetArgs: null,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 10, 19, 20),
      child: Stack(
        children: [
          Container(
            margin: micMargin ?? const EdgeInsets.only(right: 60),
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
          Container(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (micButton != null)
                  Container(
                    decoration: BoxDecoration(
                      color: resolveColor('secondary50'),
                      shape: BoxShape.circle,
                      // boxShadow: customBoxShadow,
                    ),
                    height: 50,
                    width: 50,
                    alignment: Alignment.centerRight,
                    child: micButton,
                  ),
                const SizedBox(width: 5),
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () {
                    (cubit as ChatCubit).handleTextInput();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: resolveColor('secondary50'),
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
              ],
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
                color: resolveColor('tertiary'),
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
