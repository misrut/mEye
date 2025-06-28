import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/utils/ConditionalsUtil.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class WidgetHelper {
  static Color? resolveColor({
    String? color,
    MiCubit? cubit,
  }) {
    return cubit?.themeRepository.helper.get(color);
  }

  static dynamic defaultThemeValues({
    required String componentName,
    MiCubit? cubit,
  }) {
    return cubit?.themeRepository
        .getComponentTheme(componentName: componentName);
  }

  static dynamic Function(String key) _getValueFunction({
    dynamic value,
    MiCubit? cubit,
    Map? widgetArgs,
    bool root = false,
  }) {
    dynamic getValue(String dataKey) {
      return DataUtil.getValue(
        key: dataKey,
        data: cubit?.state.data,
        extraArgs: root ? {} : widgetArgs,
        context: cubit!.context,
      );
    }

    return getValue;
  }

  static Widget? buildComponent({
    required Map? config,
    required MiCubit cubit,
    required Map? widgetArgs,
  }) {
    return cubit.miFactory.build(config, cubit, widgetArgs);
  }

  static dynamic resolveComponent({
    required dynamic config,
    required MiCubit cubit,
    required Map? widgetArgs,
  }) {
    return cubit.miFactory.resolve(config, cubit, widgetArgs ?? {});
  }

  static E? getRawValue<T, E>({
    required Param<T, E> param,
    required ComponentConfig componentConfig,
  }) {
    String key = param.key;
    dynamic value = componentConfig.config?[key];
    return (value as E?);
  }

  static dynamic resolve({
    dynamic value,
    MiCubit? cubit,
    Map? widgetArgs,
    bool root = false,
  }) {
    Function(String key) getValue = _getValueFunction(
        value: value, root: root, cubit: cubit, widgetArgs: widgetArgs);
    if (value != null) {
      if (cubit != null) {
        if (value is Map && value['condition'] != null) {
          value = ConditionalsUtil.resolveCondition(
            conditionMap: value,
            getValue: getValue,
          );
          value = resolve(
              value: value, cubit: cubit, widgetArgs: widgetArgs, root: root);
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

  static T? resolveParam<T, E>({
    required Param<T, E> param,
    required ComponentConfig componentConfig,
    Map? widgetArgs,
    bool root = false,
    required String componentName,
    E? priorityDefaultValue,
  }) {
    String key = param.key;
    dynamic value = componentConfig.config?[key];
    value = resolve(
      value: value,
      cubit: componentConfig.cubit,
      widgetArgs: widgetArgs,
      root: root,
    );
    // if value is null, use default value
    if (value == null) {
      E? defaultValue;
      if (priorityDefaultValue != null) {
        defaultValue = priorityDefaultValue;
      }
      defaultValue ??= componentConfig.cubit?.themeRepository
          .getDefaultFromComponentTheme(
              param: param, componentName: componentName);
      defaultValue ??= param.defaultValue;
      value = defaultValue;
    }
    // if value is not of type E, use helper to convert it
    if (param.helper != null && value is E) {
      return param.helper!(value);
    }
    if (T == Color && value is String) {
      return (resolveColor(color: value, cubit: componentConfig.cubit) as T?);
    }
    if (param.requiresBuild) {
      return resolveComponent(
        config: value,
        cubit: componentConfig.cubit!,
        widgetArgs: widgetArgs,
      ) as T?;
    }
    return (value as T?);
  }

  static String? resolveParamToString({
    required Param param,
    required ComponentConfig componentConfig,
    Map? widgetArgs,
    bool root = false,
    required String componentName,
    required String? priorityDefaultValue,
  }) {
    Param<dynamic, dynamic> textParam = Param(param.key);
    dynamic value = resolveParam(
      param: textParam,
      componentConfig: componentConfig,
      widgetArgs: widgetArgs,
      root: root,
      componentName: componentName,
      priorityDefaultValue: priorityDefaultValue,
    );
    return value?.toString();
  }

  static Widget buildWidget({
    required BuildContext context,
    required ComponentConfig componentConfig,
    required Param<EdgeInsets, List> padding,
    required Param<EdgeInsets, List> margin,
    required Param<Alignment, String> alignment,
    required Param<double, num> height,
    required Param<double, num> width,
    required Widget child,
    bool listenToStateChanges = true,
    required String componentName,
  }) {
    var resolvedMargin = resolveParam(
        param: margin,
        componentConfig: componentConfig,
        componentName: componentName);
    var resolvedAlignment = resolveParam(
        param: alignment,
        componentConfig: componentConfig,
        componentName: componentName);
    var resolvedHeight = resolveParam(
        param: height,
        componentConfig: componentConfig,
        componentName: componentName);
    var resolvedWidth = resolveParam(
        param: width,
        componentConfig: componentConfig,
        componentName: componentName);
    return Padding(
      padding: resolvedMargin ?? EdgeInsets.zero,
      child: SizedBox(
        height: resolvedHeight,
        width: resolvedWidth,
        child: resolvedAlignment == null
            ? child
            : Align(
                alignment: resolvedAlignment,
                child: child,
              ),
      ),
    );
  }
}
