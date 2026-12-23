import 'package:meye/meye.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class SetRoute extends MiAction {
  static const String actionType = 'setRoute';

  const SetRoute();

  @override
  Future<Map> execute(
    MiCubit cubit,  
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    DataUtil.updateValue(
      key: "\${${MapCubit.routeKey}}",
      value: action['routeConfig'],
      data: data,
      extraArgs: {},
    );
    return data;
  }
}
