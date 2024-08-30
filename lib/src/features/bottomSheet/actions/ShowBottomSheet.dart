import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ShowBottomSheet extends MiAction {
  static const String actionType = 'showBottomSheet';

  const ShowBottomSheet();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    if (action['bottomSheet'] != null) {
      Map<String, dynamic> bottomSheet = {};
      bottomSheet['config'] = action['bottomSheet'];
      bottomSheet['widgetArgs'] = widgetArgs;
      showModalBottomSheet(
        isScrollControlled: true,
        enableDrag: true,
        showDragHandle: bottomSheet['config']['showDragHandle'] ?? true,
        backgroundColor: Colors.white,
        context: cubit.context,
        builder: (context) {
          return cubit.miFactory
                  .build(bottomSheet['config'], cubit, widgetArgs) ??
              Container();
        },
      );
    }
    return data;
  }
}
