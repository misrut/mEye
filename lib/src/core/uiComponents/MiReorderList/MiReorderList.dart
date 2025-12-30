import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiReorderList extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<List, String>? listKey;
  final ParamDeprecated<String, String>? pageItemCardLine1;
  final ParamDeprecated<String, String>? pageItemCardLine2;

  const MiReorderList({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.listKey,
    required this.pageItemCardLine1,
    required this.pageItemCardLine2,
  });

  MiReorderList.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    List? listKey,
    String? pageItemCardLine1,
    String? pageItemCardLine2,
  })  : listKey = ParamDeprecated(listKey),
        pageItemCardLine1 = ParamDeprecated(pageItemCardLine1),
        pageItemCardLine2 = ParamDeprecated(pageItemCardLine2),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    if (listKey == null) {
      return const SizedBox.shrink();
    }
    Widget proxyDecorator(
        Widget child, int index, Animation<double> animation) {
      return AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? child) {
          final double animValue = Curves.easeInOut.transform(animation.value);
          final double scale = lerpDouble(1, 1.05, animValue)!;
          return Transform.scale(
            scale: scale,
            child: child,
            // child: Container(
            //   key: Key('$index'),
            //   margin: const EdgeInsets.only(bottom: 12),
            //   decoration: BoxDecoration(
            //     color: resolveParam(color) ?? resolveColor('white'),
            //     borderRadius: BorderRadius.circular(20),
            //     boxShadow: [
            //       BoxShadow(
            //         color: resolveColor('cardShadow') ??
            //             Colors.black.withOpacity(0.05),
            //         blurRadius: 12,
            //         offset: const Offset(2, 2),
            //       ),
            //     ],
            //   ),
            //   child: child,
            // ),
          );
        },
        child: child,
      );
    }

    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        if (resolveParam(listKey)?.isEmpty ?? true) {
          return Container(
            padding: const EdgeInsets.all(8),
            child: const Center(
              child: Text(
                "No items",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          );
        }
        return ReorderableListView.builder(
          proxyDecorator: proxyDecorator,
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          itemCount: (resolveParam(listKey) ?? []).length,
          onReorder: (oldIndex, newIndex) {
            if (oldIndex < newIndex) {
              newIndex -= 1;
            }
            List<Map> items = ((cubit?.getData(
                        key: listKey?.value, widgetArgs: null) as List?) ??
                    [])
                .cast<Map>()
                .toList();
            final Map item = items.removeAt(oldIndex);
            items.insert(newIndex, item);
            cubit?.updateData(
              key: listKey?.value,
              value: items,
              widgetArgs: widgetArgs,
            );
          },
          itemBuilder: (context, index) {
            Map newWidgetArgs = DataUtil.updateWidgetArgs(
                widgetArgs, [listKey?.value, '\${[$index]}']);
            String? line1;
            String? line2;
            if (pageItemCardLine1?.value != null) {
              line1 = cubit?.getData(
                key: pageItemCardLine1?.value,
                widgetArgs: newWidgetArgs,
              );
            }
            if (pageItemCardLine2?.value != null) {
              line2 = cubit?.getData(
                key: pageItemCardLine2?.value,
                widgetArgs: newWidgetArgs,
              );
            }
            return Container(
              key: Key('$index'),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: resolveParam(color) ?? resolveColor('white'),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: resolveColor('cardShadow') ??
                        Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                line1 != null
                                    ? Text(
                                        line1,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500),
                                      )
                                    : const SizedBox.shrink(),
                                line2 != null
                                    ? Text(
                                        line2,
                                      )
                                    : const SizedBox.shrink(),
                              ],
                            ),
                          ),
                        ),
                        const Icon(Icons.reorder),
                      ],
                    )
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
