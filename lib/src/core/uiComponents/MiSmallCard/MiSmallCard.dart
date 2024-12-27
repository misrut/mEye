import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImageWithDialog.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiSmallCard extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Widget, dynamic>? line1;
  final ParamDeprecated<Widget, dynamic>? line2;
  final ParamDeprecated<Widget, dynamic>? line3;
  final ParamDeprecated<Widget, dynamic>? line4;
  final ParamDeprecated<Widget, Map>? button1;
  final ParamDeprecated<Widget, Map>? button2;
  final ParamDeprecated<dynamic, String>? action;
  final ParamDeprecated<dynamic, String>? image;
  final ParamDeprecated<double, num>? borderRadius;
  final ParamDeprecated<double, num>? borderWidth;
  final ParamDeprecated<Color, String>? borderColor;

  const MiSmallCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.line1,
    required this.line2,
    required this.line3,
    required this.line4,
    required this.button1,
    required this.button2,
    required this.action,
    required this.image,
    required this.borderRadius,
    required this.borderWidth,
    required this.borderColor,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        Widget? resolvedLine1 = resolveParam(line1);
        Widget? resolvedLine2 = resolveParam(line2);
        Widget? resolvedLine3 = resolveParam(line3);
        Widget? resolvedLine4 = resolveParam(line4);
        Widget? resolvedButton1 = resolveParam(button1);
        Widget? resolvedButton2 = resolveParam(button2);
        List resolvedImage = [];
        if (resolveParam(image) is List) {
          resolvedImage = resolveParam(image) as List;
        } else if (resolveParam(image) is String) {
          resolvedImage = [resolveParam(image) as String];
        }
        var resolvedBorderRadius = resolveParam(borderRadius) ?? 16;
        var resolvedBorderColor = resolveParam(borderColor);
        var resolvedBorderWidth = resolveParam(borderWidth) ?? 0;
        if (resolvedBorderColor == null && resolvedBorderWidth > 0) {
          resolvedBorderColor = resolveColor('primary');
        }
        // if (resolvedBorderColor != null && resolvedBorderWidth == 0) {
        //   resolvedBorderWidth = 1;
        // }
        return LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              onTap: () {
                cubit?.invokeAction(
                  action: resolveParam(action),
                  widgetArgs: widgetArgs,
                );
              },
              child: Container(
                width: constraints.maxWidth,
                // margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: resolveParam(color) ?? resolveColor('white'),
                  borderRadius: BorderRadius.circular(resolvedBorderRadius),
                  border: resolvedBorderColor != null || resolvedBorderWidth > 0
                      ? Border.all(
                          color: resolvedBorderColor ??
                              resolveColor('primary') ??
                              Colors.black,
                          width: resolvedBorderWidth,
                        )
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: resolveColor('cardShadow') ??
                          Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(
                    (resolvedImage.isEmpty ? 12 : 8) - resolvedBorderWidth),
                child: Row(
                  children: [
                    if (resolvedImage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SizedBox(
                          height: 56,
                          width: 56,
                          child: MiNetworkImageWithDialog.internal(
                            key: Key("${resolvedImage[0]}"),
                            cubit: cubit,
                            widgetArgs: widgetArgs,
                            imageUrl: resolvedImage,
                            borderRadius: 8,
                          ),
                        ),
                      ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            if (resolvedLine1 != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: resolvedLine1,
                              ),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (resolvedLine2 != null)
                                            resolvedLine2,
                                          if (resolvedLine3 != null)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 4),
                                              child: resolvedLine3,
                                            ),
                                          if (resolvedLine4 != null)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 4),
                                              child: resolvedLine4,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.bottomRight,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (resolvedButton1 != null)
                                          resolvedButton1,
                                        if (resolvedButton2 != null)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 12),
                                            child: resolvedButton2,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

  // factory MismallCard.fromComponent({
  //   required MiCubit cubit,
  //   required Map widgetArgs,
  //   required Map component,
  //   required Param<Widget, dynamic>? line1,
  //   required Param<Widget, dynamic>? line2,
  //   required Param<Widget, dynamic>? line3,
  //   required Param<Widget, dynamic>? line4,
  //   required Param<Widget, Map>? button1,
  //   required Param<Widget, Map>? button2,
  // }) {
  //   return MismallCard(
  //     cubit: cubit,
  //     widgetArgs: widgetArgs,
  //     color: Param.nullable<Color, String>(
  //         component['color'], cubit.themeRepository.helper.get),
  //     width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
  //     padding: Param.nullable<EdgeInsets, List>(
  //         component['padding'], EdgeInsetsHelper.get),
  //     margin: Param.nullable<EdgeInsets, List>(
  //         component['margin'], EdgeInsetsHelper.get),
  //     alignment: Param.nullable<Alignment, String>(
  //         component['alignment'], AlignmentHelper.get),
  //     height:
  //         Param.nullable<double, num>(component['height'], DoubleHelper.get),
  //     line1: line1,
  //     line2: line2,
  //     line3: line3,
  //     line4: line4,
  //     button1: button1,
  //     button2: button2,
  //   );
  // }
