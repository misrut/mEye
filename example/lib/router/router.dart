import 'package:go_router/go_router.dart';
import 'package:meye/meye.dart';

class MyRouter extends MiRouter {
  @override
  String get initialRoute => '/home';

  /// No login route here; [MiRouter.authRedirect] only applies when an [IAuthRepository] is provided to [AppBloc].
  @override
  List<GoRoute> get extraRoutes => [];
}
