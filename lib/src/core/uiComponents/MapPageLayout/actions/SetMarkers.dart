import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class SetMarkers extends MiAction {
  static const String actionType = 'setMarkers';

  const SetMarkers();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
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
