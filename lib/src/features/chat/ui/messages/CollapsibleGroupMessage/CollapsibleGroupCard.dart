import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/WidgetHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';
import 'package:misrut_core/src/features/chat/helpers/ChatMessageCardHelper.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ProductMessage/ProductMessageCard.dart';

class CollapsibleGroupCardBody extends MiStatefulWidget {
  final Param<Map, Map>? groupCard;
  final Param<Map, Map>? childCard;
  final Param<dynamic, String>? innerChildListKey;
  final dynamic data;
  final bool active;
  final BoxConstraints constraints;
  final int? index;

  const CollapsibleGroupCardBody({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.groupCard,
    required this.childCard,
    required this.innerChildListKey,
    required this.data,
    required this.active,
    required this.constraints,
    this.index,
  });

  @override
  String get componentName => 'collapsibleGroupCardBody';

  @override
  State<CollapsibleGroupCardBody> createState() => _CollapsibleGroupCardState();
}

class _CollapsibleGroupCardState extends MiState<CollapsibleGroupCardBody>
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
  Widget build(BuildContext context) {
    super.build(context);
    return WidgetHelper.buildWidget(
      context: context,
      cubit: widget.cubit,
      widgetArgs: widget.widgetArgs,
      padding: widget.padding,
      margin: widget.margin,
      alignment: widget.alignment,
      width: widget.width,
      height: widget.height,
      child: buildWidget(context) ?? const SizedBox.shrink(),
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
    print("offset: $offset, maxOffset: $maxOffset, height: $height, y: $y");
    // if (y > targetY) {
    double scrollOffset = offset + (y - targetY);
    print("scrollOffset: $scrollOffset");
    if (scrollOffset > maxOffset) {
      scrollOffset = maxOffset;
    }
    controller.animateTo(scrollOffset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
    // }
  }

  @override
  Widget? buildWidget(BuildContext context) {
    String? categoryPhoto = widget.data['CAT_PHOTO_PATH'];
    return Column(
      crossAxisAlignment: (widget.index ?? 0) % 2 == 0
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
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
            width: getCardWidth(widget.constraints),
            height: getCardHeight(widget.constraints),
            clipBehavior: Clip.antiAliasWithSaveLayer,
            alignment: ChatMessageCardHelper.cardAlignment,
            decoration: BoxDecoration(
              color: resolveColor('white'),
              borderRadius: BorderRadius.circular(18),
              border: ChatMessageCardHelper.cardBorder(
                active: widget.active,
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
                    height: getCardHeight(widget.constraints),
                    width: getCardWidth(widget.constraints),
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
                      widget.data['CAT_NAME'] != null
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                widget.data['CAT_NAME'] ?? '',
                                maxLines: showItems ? 1 : 4,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: categoryPhoto != null
                                      ? resolveColor('onPrimary')
                                      : resolveColor('tertiary'),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                      if (!showItems && collapsed) const Spacer(),
                      if (!showItems && collapsed)
                        widget.data['CAT_DESC'] != null
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  widget.data['CAT_DESC'] ?? '',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: categoryPhoto != null
                                        ? resolveColor('onPrimary')
                                        : resolveColor('outline'),
                                    fontWeight: FontWeight.w500,
                                  ),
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
        if (!collapsed) SizedBox(height: 1, width: widget.constraints.maxWidth),
        if (showItems)
          Builder(
            builder: (context) {
              List list = widget.data[
                  DataUtil.extractKey(key: widget.innerChildListKey?.value)];
              return Column(
                children: [
                  const SizedBox(height: 6),
                  for (int i = 0; i < list.length; i++)
                    Builder(
                      builder: (context) {
                        Map newWidgetArgs = DataUtil.updateWidgetArgs(
                            widget.widgetArgs,
                            [widget.innerChildListKey?.value, '\${[$i]}']);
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
                                      "children": [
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
                                      "component": "cartAddButton",
                                      "productData": "\${this}",
                                      "alignment": "centerRight",
                                      "active": widget.active,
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
                            active: widget.active,
                            action: Param(action),
                            showMerchDetails: const Param(false),
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          )
      ],
    );
  }
}
