import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/PrintUtil.dart';

class PrintAction extends MiAction {
  static const String actionType = 'print';

  const PrintAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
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
