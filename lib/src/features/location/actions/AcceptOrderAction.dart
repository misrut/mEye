import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/MiAction.dart';

class AcceptOrderAction extends MiAction {
  static const String actionType = "acceptOrder";

  const AcceptOrderAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    cubit.context.read<IDeliveryRepository>().acceptOrder();
    return data;
  }
}
