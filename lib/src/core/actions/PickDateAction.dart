import 'package:flutter/material.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class PickDateAction extends MiAction {
  static const String actionType = 'pickDate';
  const PickDateAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    final BuildContext context = cubit.context;
    final DateTime now = DateTime.now();
    final String? initialStr =
        resolve(action['initialDate'], cubit, data, widgetArgs)?.toString();
    final DateTime initialDate =
        initialStr != null ? (DateTime.tryParse(initialStr) ?? now) : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final String isoDate = picked.toIso8601String();
      final String dateOnly = isoDate.substring(0, 10);
      if (action['stateKey'] != null) {
        DataUtil.updateValue(
          key: action['stateKey'],
          value: dateOnly,
          data: data,
          extraArgs: {},
        );
      }
      if (action['value'] != null) {
        String valueKey = action['value'].toString();
        if (!valueKey.startsWith(r'${')) {
          valueKey = '\${$valueKey}';
        }
        updateValue(
          key: valueKey,
          value: dateOnly,
          data: data,
          widgetArgs: widgetArgs,
          context: cubit.context,
        );
        if (widgetArgs != null) {
          final String rawKey = action['value']
              .toString()
              .replaceAll(RegExp(r'[${}]'), '');
          widgetArgs[rawKey] = dateOnly;
        }
      }
      if (action['then'] != null) {
        data['pickedDate'] = dateOnly;
        data['pickedDateTime'] = isoDate;
        await cubit.invokeAction(
          action: action['then'],
          stateData: data,
          widgetArgs: widgetArgs,
        );
      }
    }
    return data;
  }
}
