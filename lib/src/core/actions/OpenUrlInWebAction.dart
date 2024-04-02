import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:url_launcher/url_launcher_string.dart';

class OpenUrlInWebAction extends MiAction {
  static const String actionType = 'openUrl';

  const OpenUrlInWebAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String url = DataUtil.getValue(
      key: action['url'],
      data: data,
      extraArgs: widgetArgs,
      context: cubit.context,
    );
    await launchUrlString(
      url,
      mode: LaunchMode.externalApplication,
    );
    return data;
  }
}
