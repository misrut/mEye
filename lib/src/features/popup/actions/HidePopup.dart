import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class HidePopup extends MiAction {
  static const String actionType = 'hidePopup';

  const HidePopup();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    cubit.popupRepository?.removePopup();
    return data;
  }
}
