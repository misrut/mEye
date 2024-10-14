import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/helpers/ChatMessageCardHelper.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ProductMessage/ProductMessageCard.dart';

class CollapsibleGroupCardBody extends MiStatefulWidget {
  final Param<Map, Map>? groupCard;
  final Param<Map, Map>? childCard;
  final Param<dynamic, String>? innerChildListKey;
  final dynamic data;
  final bool active;
  final BoxConstraints constraints;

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
  });

  @override
  String get componentName => 'collapsibleGroupCardBody';

  @override
  State<CollapsibleGroupCardBody> createState() => _CollapsibleGroupCardState();
}

class _CollapsibleGroupCardState extends MiState<CollapsibleGroupCardBody> {
  bool collapsed = true;
  bool showItems = false;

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
  void initState() {
    super.initState();
  }

  @override
  Widget buildWidget(BuildContext context) {
    String? categoryPhoto = widget.data['CAT_PHOTO_PATH'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              collapsed = !collapsed;
            });
          },
          child: AnimatedContainer(
            onEnd: () {
              setState(() {
                showItems = !collapsed;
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
                    duration: const Duration(milliseconds: 400),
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
                    duration: const Duration(milliseconds: 400),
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
                          if (collapsed) Colors.black.withOpacity(0.4),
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
                      if (collapsed) const Spacer(),
                      if (collapsed)
                        widget.data['CAT_DESC'] != null
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  widget.data['CAT_DESC'] ?? '',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: categoryPhoto != null
                                        ? resolveColor('onPrimary')
                                        : resolveColor('tertiary'),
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
        if (showItems)
          Builder(
            builder: (context) {
              List list = widget.data[
                  DataUtil.extractKey(key: widget.innerChildListKey?.value)];
              return Column(
                children: [
                  const SizedBox(height: 4),
                  for (int i = 0; i < list.length; i++)
                    Builder(
                      builder: (context) {
                        Map newWidgetArgs = DataUtil.updateWidgetArgs(
                            widget.widgetArgs,
                            [widget.innerChildListKey?.value, '\${[$i]}']);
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
                            action: null,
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
