import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImageWithDialog.dart';
import 'package:meye/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/uiComponents/MiLockedOverlay/MiLockedOverlay.dart';

class MiSmallCard extends MiStatelessWidget {
  final Param<dynamic, dynamic> line1 = const Param('line1');
  final Param<dynamic, dynamic> line2 = const Param('line2');
  final Param<dynamic, dynamic> line3 = const Param('line3');
  final Param<dynamic, dynamic> line4 = const Param('line4');
  final Param<Widget, Map> button1 =
      const Param('button1', requiresBuild: true);
  final Param<Widget, Map> button2 =
      const Param('button2', requiresBuild: true);
  final Param<dynamic, dynamic> action = const Param('actionName');
  final Param<dynamic, dynamic> locked = const Param('locked');
  final Param<dynamic, dynamic> lockedAction = const Param('lockedAction');
  final Param<dynamic, dynamic> image = const Param('image');
  final Param<double, num> borderRadius =
      const Param('borderRadius', helper: DoubleHelper.get);
  final Param<double, num> borderWidth =
      const Param('borderWidth', helper: DoubleHelper.get);
  final Param<Color, String> borderColor = const Param('borderColor');
  final Param<Widget, Map> leadingButton =
      const Param('leadingButton', requiresBuild: true);

  static const componentName = 'smallCard';

  @override
  String get getComponentName => MiSmallCard.componentName;

  const MiSmallCard({
    super.key,
    required super.componentConfig,
  });

  const MiSmallCard.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiSmallCard.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    dynamic line1,
    dynamic line2,
    dynamic line3,
    dynamic line4,
    dynamic button1,
    dynamic button2,
    dynamic action,
    String? image,
    double? borderRadius,
    double? borderWidth,
    String? borderColor,
    dynamic leadingButton,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              'line1': line1,
              'line2': line2,
              'line3': line3,
              'line4': line4,
              'button1': button1,
              'button2': button2,
              'action': action,
              'image': image,
              'borderRadius': borderRadius,
              'borderWidth': borderWidth,
              'borderColor': borderColor,
              'leadingButton': leadingButton,
            },
          ),
        );

  Widget? processLine({
    required dynamic line,
    required Map lineDefault,
  }) {
    if (line != null) {
      List newLine = [];
      if (line is List) {
        newLine = line.map((item) {
          return IMiWidgetBuilder.applyDefault(
                item: item,
                componentName: MiText.componentName,
                defaults: lineDefault,
              ) ??
              item;
        }).toList();
      } else {
        newLine = [
          IMiWidgetBuilder.applyDefault(
                item: line,
                componentName: MiText.componentName,
                defaults: lineDefault,
              ) ??
              line
        ];
      }
      // newLine = newLine
      //     .map((e) => buildComponent(e, widgetArgs))
      //     .whereType<Widget>()
      //     .toList();
      // newLine = newLine.map((e) => Flexible(child: e)).toList();
      return MiRow.builder(
        componentConfig.copyWith(
          config: {
            'children': newLine,
            'flexibleChildren': true,
            'spacing': 12,
            'runSpacing': 2,
          },
        ),
      );
    }
    return null;
  }

  final Map _line1TextDefault = const {
    'size': 16,
    'weight': 600,
    'color': 't1',
    'maxLines': 2,
  };

  final Map _line2TextDefault = const {
    'size': 15,
    'weight': 400,
    'color': 't4',
    'maxLines': 2,
  };

  final Map _line3TextDefault = const {
    'size': 14,
    'weight': 300,
    'color': 't4',
    'maxLines': 1,
  };

  final Map _line4TextDefault = const {
    'size': 15,
    'weight': 500,
    'color': 't1',
  };

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        Widget? resolvedLine1 = processLine(
            line: resolveParam(line1), lineDefault: _line1TextDefault);
        Widget? resolvedLine2 = processLine(
            line: resolveParam(line2), lineDefault: _line2TextDefault);
        Widget? resolvedLine3 = processLine(
            line: resolveParam(line3), lineDefault: _line3TextDefault);
        Widget? resolvedLine4 = processLine(
            line: resolveParam(line4), lineDefault: _line4TextDefault);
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
        Widget? resolvedLeadingButton = resolveParam(leadingButton);
        // if (resolvedBorderColor != null && resolvedBorderWidth == 0) {
        //   resolvedBorderWidth = 1;
        // }
        final card = LayoutBuilder(
          builder: (context, constraints) {
            var resolvedAction = resolveParam(action);
            return GestureDetector(
              onTap: () {
                cubit?.invokeAction(
                  action: resolvedAction,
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
                    if (resolvedLeadingButton != null && resolvedImage.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: resolvedLeadingButton,
                      ),
                    Expanded(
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
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 12),
                                            child: resolvedButton1,
                                          ),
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
        if (resolveParam(locked) != true) return card;
        final resolvedLockedAction = resolveParam(lockedAction);
        return MiLockedOverlay.card(
          child: card,
          onLockedTap: resolvedLockedAction == null
              ? null
              : () {
                  cubit?.invokeAction(
                    action: resolvedLockedAction,
                    widgetArgs: widgetArgs,
                  );
                },
          iconColor: resolveColor('onSurface'),
        );
      },
    );
  }
}
