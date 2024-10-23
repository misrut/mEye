import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class ShowPopup extends MiAction {
  static const String actionType = 'showPopup';

  const ShowPopup();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    if (action['popup'] != null) {
      cubit.snackbarRepository?.showSnackbar(snackbar: action['snackbar']);
    }
    return data;
  }
}
