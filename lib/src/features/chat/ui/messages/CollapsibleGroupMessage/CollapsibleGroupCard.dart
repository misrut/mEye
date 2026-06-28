import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/WidgetHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart' as old;
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/features/chat/cubit/ChatCubit.dart';
import 'package:meye/src/features/chat/helpers/ChatMessageCardHelper.dart';
import 'package:meye/src/features/chat/ui/messages/ProductMessage/ProductMessageCard.dart';

class CollapsibleGroupCardBody extends MiStatefulWidget {
  final Param<Map, Map> groupCard = const Param('groupCard');
  final Param<Map, Map> childCard = const Param('childCard');
  final Param<dynamic, String> innerChildListKey =
      const Param('innerChildListKey');
  final Param<dynamic, dynamic> data = const Param('data');
  final Param<bool, bool> active = const Param('active');
  final Param<BoxConstraints, BoxConstraints> constraints =
      const Param('constraints');
  final Param<int, int> index = const Param('index');
  final Param<bool, bool> startAsCollapsed =
      const Param('startAsCollapsed', defaultValue: true);

  const CollapsibleGroupCardBody({
    super.key,
    required super.componentConfig,
  });

  const CollapsibleGroupCardBody.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'collapsibleGroupCardBody';
  @override
  String get getComponentName => componentName;

  @override
  State<CollapsibleGroupCardBody> createState() => _CollapsibleGroupCardState();
}

class _CollapsibleGroupCardState extends MiWidgetState<CollapsibleGroupCardBody>
    with AutomaticKeepAliveClientMixin {
  bool collapsed = true;
  bool showItems = false;

  final GlobalKey _key = GlobalKey();

  double getHalfWidth(BoxConstraints constraints) {
    return (constraints.maxWidth / 2) - 4;
  }

  double getCardWidth(BoxConstraints constraints) {
    return collapsed ? getHalfWidth(constraints) : constraints.maxWidth;
  }

  double getCardHeight(BoxConstraints constraints) {
    return collapsed ? 200 : 70;
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    collapsed = resolveParam(widget.startAsCollapsed) ?? true;
    showItems = !collapsed;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return WidgetHelper.buildWidget(
      context: context,
      componentConfig: widget.componentConfig,
      padding: widget.padding,
      margin: widget.margin,
      alignment: widget.alignment,
      width: widget.width,
      height: widget.height,
      child: buildWidget(context) ?? const SizedBox.shrink(),
      componentName: widget.getComponentName,
    );
  }

  void scrollToFocus() {
    ScrollController controller = (widget.cubit as ChatCubit).scrollController;
    double offset = controller.offset;
    double maxOffset = controller.position.maxScrollExtent;
    RenderBox? box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) {
      return;
    }
    Offset position = box.localToGlobal(Offset.zero);
    double y = position.dy;
    double height = MediaQuery.of(context).size.height;
    double targetY = (height / 4);
    double scrollOffset = offset + (y - targetY);
    if (scrollOffset > maxOffset) {
      scrollOffset = maxOffset;
    }
    controller.animateTo(scrollOffset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
  }

  @override
  Widget? buildWidget(BuildContext context) {
    dynamic data = resolveParam(widget.data);
    int index = resolveParam(widget.index) ?? 0;
    bool active = resolveParam(widget.active) ?? true;
    BoxConstraints constraints = resolveParam(widget.constraints)!;
    String? categoryPhoto = data['CAT_PHOTO_PATH'];
    String resolvedColor = categoryPhoto != null ? 'onPrimary' : 'secondary';
    return Column(
      crossAxisAlignment:
          (index) % 2 == 0 ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        GestureDetector(
          key: _key,
          onTap: () {
            // scrollToFocus();
            setState(() {
              collapsed = !collapsed;
            });
          },
          child: AnimatedContainer(
            onEnd: () {
              setState(() {
                showItems = !collapsed;
              });
              Future.delayed(const Duration(milliseconds: 100)).then((_) {
                scrollToFocus();
              });
            },
            curve: Curves.easeIn,
            duration: const Duration(milliseconds: 300),
            width: getCardWidth(constraints),
            height: getCardHeight(constraints),
            clipBehavior: Clip.antiAliasWithSaveLayer,
            alignment: ChatMessageCardHelper.cardAlignment,
            decoration: BoxDecoration(
              color: resolveColor('white'),
              borderRadius: BorderRadius.circular(18),
              border: ChatMessageCardHelper.cardBorder(
                active: active,
                hasBorder: ChatMessageCardHelper.hasBorder,
                cubit: widget.cubit!,
              ),
              boxShadow: ChatMessageCardHelper.cardShadow,
            ),
            child: Stack(
              children: [
                if (categoryPhoto != null)
                  AnimatedContainer(
                    curve: Curves.easeIn,
                    duration: const Duration(milliseconds: 300),
                    height: getCardHeight(constraints),
                    width: getCardWidth(constraints),
                    child: MiNetworkImage.internal(
                      cubit: widget.cubit,
                      widgetArgs: widget.widgetArgs,
                      imageUrl: categoryPhoto,
                      borderRadius: 18,
                    ),
                  ),
                if (categoryPhoto != null)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeIn,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.black.withOpacity(0.6),
                          Colors.black.withOpacity(0.3),
                          if (collapsed) Colors.black.withOpacity(0),
                          if (collapsed) Colors.black.withOpacity(0),
                          if (collapsed) Colors.black.withOpacity(0),
                          if (collapsed) Colors.black.withOpacity(0.5),
                          if (collapsed) Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      data['CAT_NAME'] != null
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: MiText.internal(
                                  cubit: widget.cubit,
                                  widgetArgs: widget.widgetArgs,
                                  text: data['CAT_NAME'] ?? '',
                                  maxLines: showItems ? 1 : 4,
                                  style: 'titleMedium',
                                  size: 18,
                                  casing: 'uppercase',
                                  color: resolvedColor),
                            )
                          : const SizedBox.shrink(),
                      if (!showItems && collapsed) const Spacer(),
                      if (!showItems && collapsed)
                        data['CAT_DESC'] != null
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: MiText.internal(
                                  cubit: widget.cubit,
                                  widgetArgs: widget.widgetArgs,
                                  text: data['CAT_DESC'] ?? '',
                                  maxLines: 2,
                                  style: 'bodyMedium',
                                  color: categoryPhoto != null
                                      ? 'onPrimary'
                                      : 'outline',
                                ),
                              )
                            : const SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!collapsed) SizedBox(height: 1, width: constraints.maxWidth),
        if (showItems)
          const SizedBox(height: 6),
        if (showItems)
          ResponsiveBuilder(
            builder: (context, constraints, layoutType) {
              List list = data[DataUtil.extractKey(
                  key: getRawValue(widget.innerChildListKey)!)];
              return Wrap(
                spacing: 8,
                children: [
                  for (int i = 0; i < list.length; i++)
                    SizedBox(
                      width: layoutType == LayoutType.compact
                          ? constraints.maxWidth
                          : getHalfWidth(constraints),
                      child: Builder(
                        builder: (context) {
                          Map newWidgetArgs = DataUtil.updateWidgetArgs(
                              widget.widgetArgs, [
                            getRawValue(widget.innerChildListKey)!,
                            '\${[$i]}'
                          ]);
                          Map action = {
                            "actionType": "showBottomSheet",
                            "bottomSheet": {
                              "component": "defaultBottomSheet",
                              "margin": [12],
                              "childComponent": {
                                "component": "column",
                                "spacing": 0,
                                "children": [
                                  {
                                    "condition": [
                                      "isNotNull",
                                      "\${ITEM_PHOTO_PATH}",
                                    ],
                                    "true": {
                                      "component": "imageCarousel",
                                      "imageUrls": "\${ITEM_PHOTO_PATH}",
                                      "aspectRatio": 1,
                                      "borderRadius": 23,
                                    },
                                  },
                                  {
                                    "component": "spacing",
                                    "height": 10,
                                  },
                                  {
                                    "component": "column",
                                    "spacing": 0,
                                    "margin": [6],
                                    "children": [
                                      {
                                        "component": "text",
                                        "text": "\${ITEM_NAME}",
                                        "size": 18,
                                        "weight": 700,
                                      },
                                      {
                                        "component": "spacing",
                                        "height": 4,
                                      },
                                      {
                                        "component": "row",
                                        "spacing": 0,
                                        "children": [
                                          {
                                            "condition": [
                                              "and",
                                              [
                                                "isNotNull",
                                                "\${ITEM_LISTING_PRICE}"
                                              ],
                                              [
                                                "notEqualsTo",
                                                "\${ITEM_LISTING_PRICE}",
                                                "\${ITEM_PRICE}"
                                              ]
                                            ],
                                            "true": {
                                              "component": "row",
                                              "spacing": 0,
                                              "children": [
                                                {
                                                  "component": "text",
                                                  "text": "₹\${ITEM_LISTING_PRICE}",
                                                  "size": 16,
                                                  "weight": 500,
                                                  "color": "t4",
                                                  "decoration": "lineThrough"
                                                },
                                                {
                                                  "component": "spacing",
                                                  "width": 6
                                                }
                                              ]
                                            }
                                          },
                                          {
                                            "component": "text",
                                            "text": "₹\${ITEM_PRICE}",
                                            "size": 16,
                                            "weight": 500,
                                          },
                                          {
                                            "component": "spacing",
                                            "width": 12,
                                          },
                                          {
                                            "condition": [
                                              "isNotNull",
                                              "\${TAG_ID}",
                                            ],
                                            "true": {
                                              "component": "container",
                                              "padding": [8, 4],
                                              "color": "\${TAG_COLOUR}",
                                              "borderRadius": 30,
                                              "child": {
                                                "component": "text",
                                                "text": "\${TAG_NAME}",
                                                "size": 12,
                                                "weight": 600,
                                                "color": "white",
                                              }
                                            }
                                          }
                                        ]
                                      },
                                      {
                                        "component": "spacing",
                                        "height": 6,
                                      },
                                      {
                                        "condition": [
                                          "isNotNull",
                                          "\${ITEM_DESC}",
                                        ],
                                        "true": {
                                          "component": "text",
                                          "text": "\${ITEM_DESC}",
                                          "size": 14,
                                          "weight": 400,
                                          "color": "outline",
                                          "maxLines": 12,
                                        },
                                      },
                                      {
                                        "component": "spacing",
                                        "height": 8,
                                      },
                                      {
                                        "condition": [
                                          "isNotNull",
                                          "\${COMBO_ITEMS}",
                                        ],
                                        "true": {
                                          "component": "section",
                                          "sectionType": "list",
                                          "listKey": "\${COMBO_ITEMS}",
                                          "childComponent": {
                                            "component": "text",
                                            "text": "\${COMBO_ITEM_NAME} x\${COMBO_QTY}",
                                            "size": 14,
                                            "weight": 400,
                                            "color": "outline",
                                          },
                                        },
                                      },
                                      {
                                        "component": "spacing",
                                        "height": 8,
                                      },
                                      {
                                        "component": "cartAddButton",
                                        "productData": "\${this}",
                                        "alignment": "centerRight",
                                        "active": resolveParam(widget.active),
                                      },
                                    ],
                                  }
                                ],
                              },
                            },
                          };
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ProductMessageCard(
                              cubit: widget.cubit!,
                              widgetArgs: newWidgetArgs,
                              padding: null,
                              margin: null,
                              alignment: null,
                              color: null,
                              width: null,
                              height: null,
                              data: list[i],
                              active: active,
                              action: old.ParamDeprecated(action),
                              showMerchDetails: const old.ParamDeprecated(false),
                              showCartButton: const old.ParamDeprecated(true),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          )
      ],
    );
  }
}
