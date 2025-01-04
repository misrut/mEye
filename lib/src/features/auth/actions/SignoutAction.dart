import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class SignoutAction extends MiAction {
  static const String actionType = 'signout';

  const SignoutAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    cubit.authRepository?.signOut();
    return data;
  }
}
