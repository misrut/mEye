import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/MiAction.dart';

class MarkAsDeliveredAction extends MiAction {
  static const String actionType = "markAsDelivered";

  const MarkAsDeliveredAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    // await cubit.deliveryRepository?.markAsDelivered();
    cubit.context.read<IDeliveryRepository>().markAsDelivered();
    return data;
  }
}
