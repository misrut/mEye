import 'package:equatable/equatable.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';

class ComponentConfig extends Equatable {
  final Map? config;
  final MiCubit? cubit;
  final Map? widgetArgs;

  const ComponentConfig({
    this.config,
    this.cubit,
    this.widgetArgs,
  });

  ComponentConfig copyWith({
    Map? config,
    MiCubit? cubit,
    Map? widgetArgs,
  }) {
    return ComponentConfig(
      config: config ?? this.config,
      cubit: cubit ?? this.cubit,
      widgetArgs: widgetArgs ?? this.widgetArgs,
    );
  }

  // factory ComponentConfig.fromParams({
  //   Map? config,
  //   MiCubit? cubit,
  //   Map? widgetArgs,
  // }) {
  //   return ComponentConfig(
  //     config: config ?? this.config,
  //     cubit: cubit ?? this.cubit,
  //     widgetArgs: widgetArgs ?? this.widgetArgs,
  //   );
  // }

  @override
  List<Object?> get props => [config, cubit, widgetArgs];
}
