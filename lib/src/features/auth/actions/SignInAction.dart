import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class SignInAction extends MiAction {
  static const String actionType = 'signIn';

  const SignInAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    if (action["token"] != null) {
      String resolvedToken =
          await resolve(action["token"], cubit, data, widgetArgs);
      await cubit.authRepository?.completeSignIn(
        userId: action["userId"],
        token: resolvedToken,
      );
    }
    if (cubit.context.mounted) {
      GoRouter.of(cubit.context).replace("/home");
    }
    return data;
  }
}
