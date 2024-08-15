import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/PrintUtil.dart';

class PrintAction extends MiAction {
  static const String actionType = 'print';

  const PrintAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    if (action['documentType'] == "orderInvoice") {
      var orderData = resolve(action['orderData'], cubit, data, {});
      var merchData = resolve(action['merchData'], cubit, data, {});
      await PrintUtil.printOrderInvoice(
        config: {},
        orderData: orderData,
        merchData: merchData,
      );
    }
    return data;
  }
}
