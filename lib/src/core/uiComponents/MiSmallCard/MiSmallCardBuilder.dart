import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';

import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';

import 'MiSmallCard.dart';

class MiSmallCardBuilder implements IMiWidgetBuilder {
  static const componentName = 'smallCard';

  const MiSmallCardBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiSmallCard(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(
          component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height: ParamDeprecated.nullable<double, num>(
          component['height'], DoubleHelper.get),
      line1: ParamDeprecated.nullable<Widget, Map>(_processLine(
        factory: factory,
        cubit: cubit,
        widgetArgs: widgetArgs,
        line: component['line1'],
        lineDefault: _line1TextDefault,
      )),
      line2: ParamDeprecated.nullable<Widget, Map>(_processLine(
        factory: factory,
        cubit: cubit,
        widgetArgs: widgetArgs,
        line: component['line2'],
        lineDefault: _line2TextDefault,
      )),
      line3: ParamDeprecated.nullable<Widget, Map>(_processLine(
        factory: factory,
        cubit: cubit,
        widgetArgs: widgetArgs,
        line: component['line3'],
        lineDefault: _line3TextDefault,
      )),
      line4: ParamDeprecated.nullable<Widget, Map>(_processLine(
        factory: factory,
        cubit: cubit,
        widgetArgs: widgetArgs,
        line: component['line4'],
        lineDefault: _line4TextDefault,
      )),
      button1: ParamDeprecated.nullable<Widget, Map>(
        factory.resolve(component['button1'], cubit, widgetArgs),
      ),
      button2: ParamDeprecated.nullable<Widget, Map>(
        factory.resolve(component['button2'], cubit, widgetArgs),
      ),
      action:
          ParamDeprecated.nullable<dynamic, String>(component['actionName']),
      image: ParamDeprecated.nullable<List, String>(component['image']),
      borderRadius: ParamDeprecated.nullable<double, num>(
          component['borderRadius'], DoubleHelper.get),
      borderWidth: ParamDeprecated.nullable<double, num>(
          component['borderWidth'], DoubleHelper.get),
      borderColor: ParamDeprecated.nullable<Color, String>(
          component['borderColor'], cubit.themeRepository.helper.get),
    );
  }

  Widget? _processLine({
    required MiFactory factory,
    required MiCubit cubit,
    required Map widgetArgs,
    required dynamic line,
    required Map lineDefault,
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
          .map((e) => factory.resolve(e, cubit, widgetArgs))
          .whereType<Widget>()
          .toList();
      return MiRow(
        cubit: cubit,
        widgetArgs: widgetArgs,
        children: ParamDeprecated.nullable<List<Widget>, List>(newLine),
        spacing: const ParamDeprecated<double, num>(12, DoubleHelper.get),
        runSpacing: const ParamDeprecated<double, num>(2, DoubleHelper.get),
      );
    }
    return null;
  }

  Map? _getTextMapFromItem({
    required dynamic item,
    required Map textDefault,
  }) {
    Map? text;
    if (item is String) {
      text = {
        'component': 'text',
        'text': item,
      };
    } else if (item is Map && item['component'] == MiText.componentName) {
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
}
