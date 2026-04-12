import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

class SetMarkers extends MiAction {
  static const String actionType = 'setMarkers';

  const SetMarkers();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    DataUtil.updateValue(
      key: "\${${MapCubit.markerKey}}",
      value: action['markers'],
      data: data,
      extraArgs: {},
    );
    return data;
  }
}
