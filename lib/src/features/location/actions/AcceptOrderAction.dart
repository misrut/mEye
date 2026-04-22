import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/MiAction.dart';

class AcceptOrderAction extends MiAction {
  static const String actionType = "acceptOrder";

  const AcceptOrderAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    cubit.context.read<IDeliveryRepository>().acceptOrder();
    return data;
  }
}
