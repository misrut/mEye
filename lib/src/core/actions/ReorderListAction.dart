import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ReorderListAction extends MiAction {
  static const String actionType = 'reorderList';

  const ReorderListAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    dynamic pageTitle = resolve(action['pageTitle'], cubit, data, widgetArgs);
    Map pageItemsApi = resolve(action['pageItemsApi'], cubit, data, widgetArgs,
        deep: true, canReturnNull: true);
    Map pageArgs = {
      "reorderListKey": action['reorderListKey'],
      "pageTitle": pageTitle,
      "pageItemsApi": pageItemsApi,
      "pageItemCardLine1": action['pageItemCardLine1'],
      "pageItemCardLine2": action['pageItemCardLine2'],
      "pageSaveApi": action['pageSaveApi'],
    };
    data = await cubit.resolveAction(
      action: [
        {
          "actionType": "navigate",
          "navigationType": "push",
          "pageName": "reorder-list",
          "refresh": true,
          "pageArgs": pageArgs,
        }
      ],
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
