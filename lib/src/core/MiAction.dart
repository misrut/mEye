import 'dart:async';
import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/ConditionalsUtil.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

abstract class MiAction {
  const MiAction();

  FutureOr<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  );

  dynamic resolve(
    dynamic value,
    MiCubit cubit,
    Map data,
    Map? widgetArgs, {
    bool deep = false,
    bool canReturnNull = false,
  }) {
    dynamic getValueByKey(String dataKey) {
      return getValue(
          key: dataKey,
          data: data,
          widgetArgs: widgetArgs,
          cubit: cubit,
          canReturnNull: true);
    }

    if (value is Map && value['condition'] != null) {
      value = ConditionalsUtil.resolveCondition(
        conditionMap: value,
        getValue: getValueByKey,
      );
    }
    if (deep) {
      value = DataUtil.resolveValue(
        value: value,
        data: data,
        extraArgs: widgetArgs,
        context: cubit.context,
        canReturnNull: canReturnNull,
      );
    } else {
      if (value is String) {
        value = getValue(
          key: value,
          data: data,
          widgetArgs: widgetArgs,
          cubit: cubit,
          canReturnNull: canReturnNull,
        );
      }
    }
    return value;
  }

  dynamic getValue({
    required String key,
    required MiCubit cubit,
    required Map data,
    required Map? widgetArgs,
    bool canReturnNull = true,
  }) {
    return DataUtil.getValue(
      key: key,
      data: data,
      extraArgs: widgetArgs,
      context: cubit.context,
      canReturnNull: canReturnNull,
    );
  }

  dynamic updateValue({
    required String key,
    required dynamic value,
    required Map data,
    required Map? widgetArgs,
    BuildContext? context,
  }) {
    return DataUtil.updateValue(
      key: key,
      value: value,
      data: data,
      extraArgs: widgetArgs,
      context: context,
    );
  }
}
