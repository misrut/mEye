import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';

class RestartAppAction extends MiAction {
  static const String actionType = 'restartApp';

  const RestartAppAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    cubit.context.read<AppBloc>().add(const AppStarted());
    return data;
  }
}
