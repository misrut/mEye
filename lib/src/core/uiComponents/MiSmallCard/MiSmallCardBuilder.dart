import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiTextBuilder.dart';

import 'MiSmallCard.dart';

class MiSmallCardBuilder implements IMiWidgetBuilder {
  static const componentName = 'smallCard';

  const MiSmallCardBuilder();

  @override
  Widget build(
    Map<String, dynamic> component,
    MiFactory factory,
    Map<String, dynamic> widgetArgs,
  ) {
    return MiSmallCard(
      cubit: factory.cubit,
      widgetArgs: widgetArgs,
      color: Param.nullable<Color, String>(
          component['color'], factory.cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      line1: Param.nullable<Widget, Map<String, dynamic>>(_processLine(
        factory: factory,
        widgetArgs: widgetArgs,
        line: component['line1'],
        lineDefault: _line1TextDefault,
      )),
      line2: Param.nullable<Widget, Map<String, dynamic>>(_processLine(
        factory: factory,
        widgetArgs: widgetArgs,
        line: component['line2'],
        lineDefault: _line2TextDefault,
      )),
      line3: Param.nullable<Widget, Map<String, dynamic>>(_processLine(
        factory: factory,
        widgetArgs: widgetArgs,
        line: component['line3'],
        lineDefault: _line3TextDefault,
      )),
      line4: Param.nullable<Widget, Map<String, dynamic>>(_processLine(
        factory: factory,
        widgetArgs: widgetArgs,
        line: component['line4'],
        lineDefault: _line4TextDefault,
      )),
      button1: Param.nullable<Widget, Map<String, dynamic>>(
        factory.resolve(component['button1'], widgetArgs),
      ),
      button2: Param.nullable<Widget, Map<String, dynamic>>(
        factory.resolve(component['button2'], widgetArgs),
      ),
      action: Param.nullable<dynamic, String>(component['actionName']),
      image: Param.nullable<List, String>(component['image']),
      borderRadius: Param.nullable<double, num>(
          component['borderRadius'], DoubleHelper.get),
      borderWidth: Param.nullable<double, num>(
          component['borderWidth'], DoubleHelper.get),
      borderColor: Param.nullable<Color, String>(
          component['borderColor'], factory.cubit.themeRepository.helper.get),
    );
  }

  Widget? _processLine({
    required MiFactory factory,
    required Map<String, dynamic> widgetArgs,
    required dynamic line,
    required Map<String, dynamic> lineDefault,
  }) {
    if (line != null) {
      List newLine = [];
      if (line is List) {
        newLine = line.map((item) {
          return _getTextMapFromItem(item: item, textDefault: lineDefault) ??
              item;
        }).toList();
      } else {
        newLine = [
          _getTextMapFromItem(item: line, textDefault: lineDefault) ?? line
        ];
      }
      newLine = newLine
          .map((e) => factory.resolve(e, widgetArgs))
          .whereType<Widget>()
          .toList();
      return MiRow(
        cubit: factory.cubit,
        widgetArgs: widgetArgs,
        children: Param.nullable<List<Widget>, List>(newLine),
        spacing: const Param<double, num>(12, DoubleHelper.get),
        runSpacing: const Param<double, num>(2, DoubleHelper.get),
      );
    }
    return null;
  }

  Map<String, dynamic>? _getTextMapFromItem({
    required dynamic item,
    required Map<String, dynamic> textDefault,
  }) {
    Map<String, dynamic>? text;
    if (item is String) {
      text = {
        'component': 'text',
        'text': item,
      };
    } else if (item is Map<String, dynamic> &&
        item['component'] == MiTextBuilder.componentName) {
      text = item;
    }
    if (text != null) {
      text['size'] = text['size'] ?? textDefault['size'];
      text['weight'] = text['weight'] ?? textDefault['weight'];
      text['color'] = text['color'] ?? textDefault['color'];
      text['maxLines'] = text['maxLines'] ?? textDefault['maxLines'];
      text['collapsible'] = text['collapsible'] ?? textDefault['collapsible'];
      return text;
    }
    return null;
  }

  final Map<String, dynamic> _line1TextDefault = const {
    'size': 16,
    'weight': 600,
    'color': 't1',
    'maxLines': 2,
  };

  final Map<String, dynamic> _line2TextDefault = const {
    'size': 15,
    'weight': 400,
    'color': 't4',
    'maxLines': 2,
  };

  final Map<String, dynamic> _line3TextDefault = const {
    'size': 14,
    'weight': 300,
    'color': 't4',
    'maxLines': 1,
    'collapsible': true
  };

  final Map<String, dynamic> _line4TextDefault = const {
    'size': 15,
    'weight': 500,
    'color': 't1',
  };
}
