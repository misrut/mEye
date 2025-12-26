import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/utils/ConditionalsUtil.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

@Deprecated(
    "Use the new WidgetHelper in WidgetHelper.dart instead. This class will be removed by the end of February 2025")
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
    return cubit?.themeRepository.themeData[componentName];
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
    required Map? componentConfig,
    required Map? widgetArgs,
    required MiCubit cubit,
  }) {
    return cubit.miFactory.build(componentConfig, cubit, widgetArgs);
  }

  static dynamic resolveComponent({
    required Map componentConfig,
    required Map? widgetArgs,
    required MiCubit cubit,
  }) {
    return cubit.miFactory.build(componentConfig, cubit, widgetArgs);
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
    ParamDeprecated<T, E>? param,
    MiCubit? cubit,
    Map? widgetArgs,
    bool root = false,
  }) {
    if (param != null) {
      dynamic value = param.value;
      Function(String key) getValue = _getValueFunction(
          value: value, root: root, cubit: cubit, widgetArgs: widgetArgs);
      if (cubit != null) {
        if (value is Map && value['condition'] != null) {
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

  static String? resolveParamToString({
    ParamDeprecated? param,
    MiCubit? cubit,
    Map? widgetArgs,
    bool root = false,
  }) {
    ParamDeprecated<dynamic, dynamic> textParam = ParamDeprecated(param?.value);
    dynamic value = resolveParam(
      param: textParam,
      cubit: cubit,
      widgetArgs: widgetArgs,
      root: root,
    );
    return value?.toString();
  }

  static Widget buildWidget({
    required BuildContext context,
    required MiCubit? cubit,
    required Map? widgetArgs,
    required ParamDeprecated<EdgeInsets, List>? padding,
    required ParamDeprecated<EdgeInsets, List>? margin,
    required ParamDeprecated<Alignment, String>? alignment,
    required ParamDeprecated<double, num>? width,
    required ParamDeprecated<double, num>? height,
    required Widget child,
    bool listenToStateChanges = true,
  }) {
    var resolvedAlignment =
        resolveParam(param: alignment, cubit: cubit, widgetArgs: widgetArgs);
    var resolvedMargin =
        resolveParam(param: margin, cubit: cubit, widgetArgs: widgetArgs);
    var resolvedHeight =
        resolveParam(param: height, cubit: cubit, widgetArgs: widgetArgs);
    var resolvedWidth =
        resolveParam(param: width, cubit: cubit, widgetArgs: widgetArgs);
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
