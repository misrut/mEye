import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/utils/ConditionalsUtil.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

abstract class MiStatelessWidget extends StatelessWidget {
  final MiCubit? cubit;
  final Map<String, dynamic>? widgetArgs;
  final Param<EdgeInsets, List>? padding;
  final Param<EdgeInsets, List>? margin;
  final Param<Alignment, String>? alignment;
  final Param<Color, String>? color;
  final Param<double, num>? width;
  final Param<double, num>? height;

  String get componentName => 'statelessWidget';

  const MiStatelessWidget({
    super.key,
    required this.cubit,
    required this.widgetArgs,
    required this.padding,
    required this.margin,
    required this.alignment,
    required this.color,
    required this.width,
    required this.height,
  });

  dynamic get defaultThemeValues =>
      cubit?.themeRepository.themeData[componentName];

  dynamic _getValue(String dataKey, [Map<String, dynamic>? widgetArgs]) {
    return DataUtil.getValue(
      key: dataKey,
      data: cubit?.state.data,
      extraArgs: widgetArgs ?? this.widgetArgs,
      context: cubit!.context,
    );
  }

  dynamic resolve(
    dynamic value, {
    bool root = false,
    Map<String, dynamic>? widgetArgs,
  }) {
    dynamic getValue(String dataKey) {
      if (root) {
        return _getValue(dataKey, {});
      }
      return _getValue(dataKey, widgetArgs);
    }
    if (value != null) {
      if (cubit != null) {
        if (value is Map<String, dynamic> && value['condition'] != null) {
          value = ConditionalsUtil.resolveCondition(
            conditionMap: value,
            getValue: getValue,
          );
          value = resolve(value, root: root, widgetArgs: widgetArgs);
        }
        if (value is String) {
          if (value.isNotEmpty && value[0] == '\$') {
            value = getValue(value);
          } else {
            value = getValue(value) ?? value;
          }
        }
      }
      return value;
    }
    return null;
  }

  T? resolveParam<T, E>(
    Param<T, E>? param, {
    bool root = false,
    Map<String, dynamic>? widgetArgs,
  }) {
    dynamic getValue(String dataKey) {
      if (root) {
        return _getValue(dataKey, {});
      }
      return _getValue(dataKey, widgetArgs);
    }

    if (param != null) {
      dynamic value = param.value;
      if (cubit != null) {
        if (value is Map<String, dynamic> && value['condition'] != null) {
          value = ConditionalsUtil.resolveCondition(
            conditionMap: value,
            getValue: getValue,
          );
        }
        if (value is String) {
          if (value.isNotEmpty && value[0] == '\$') {
            value = getValue(value);
          } else {
            value = getValue(value) ?? value;
          }
        }
      }
      value ??= param.defaultValue;
      if (param.helper != null) {
        return param.helper!(value);
      }
      return (value as T?);
    }
    return null;
  }

  Color? resolveColor(String? color) {
    return cubit?.themeRepository.helper.get(color);
    // return ColorHelper(themeData: theme).get(color);
  }

  String? resolveParamToString(Param<String, String>? param) {
    Param<dynamic, dynamic> textParam = Param(param?.value);
    dynamic value = resolveParam(textParam);
    return value?.toString();
  }

  @override
  Widget build(BuildContext context) {
    var resolvedAlignment = resolveParam(alignment);
    // TODO: handle null from buildWidget
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, state) {
        return Padding(
          padding: resolveParam(margin) ?? EdgeInsets.zero,
          child: SizedBox(
            height: resolveParam(height),
            width: resolveParam(width),
            child: resolvedAlignment == null
                ? buildWidget(context)
                : Align(
                    alignment: resolvedAlignment,
                    child: buildWidget(context),
                  ),
          ),
        );
      },
    );
  }

  Widget? buildWidget(BuildContext context);
}
