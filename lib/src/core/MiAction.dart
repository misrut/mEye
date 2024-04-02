import 'dart:async';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/ConditionalsUtil.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

abstract class MiAction {
  const MiAction();

  FutureOr<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  );

  dynamic resolve(
    dynamic value,
    MiCubit cubit,
    Map<String, dynamic> data,
    Map<String, dynamic>? widgetArgs, {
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

    if (value is Map<String, dynamic> && value['condition'] != null) {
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
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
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
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  }) {
    return DataUtil.updateValue(
      key: key,
      value: value,
      data: data,
      extraArgs: widgetArgs,
    );
  }
}
