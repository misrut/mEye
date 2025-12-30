import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/StateVariable.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

export 'package:misrut_core/src/core/models/StateVariable.dart';

abstract class MiStatefulWidgetOld extends MiStatelessWidgetDeprecated {
  const MiStatefulWidgetOld({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
  });

  @override
  String get componentName;

  String get uniqueKey;

  final StateVariable<bool?> initialized =
      const StateVariable('initialized', null);

  List<StateVariable> get getStateVariables;

  String stateKey([String? key]) {
    if (key != null) {
      return "\${$componentName$uniqueKey.$key}";
    }
    return "\${$componentName$uniqueKey}";
  }

  T get<T>(StateVariable<T> stateVariable) {
    return cubit?.getData(
      key: stateKey(stateVariable.name),
      widgetArgs: {},
    );
  }

  void update<T>(StateVariable<T> stateVariable, T value) {
    String updatedKey = stateKey(stateVariable.name);
    cubit?.updateData(
      key: updatedKey,
      value: value,
      widgetArgs: {},
    );
  }

  void initWidget() {
    String updatedKey = stateKey();
    cubit?.updateData(
      key: updatedKey,
      value: {},
      widgetArgs: {},
    );
    update(initialized, false);
    for (var stateVariable in getStateVariables) {
      update(stateVariable, stateVariable.value);
    }
  }

  Future<void> initState();

  void checkInit() async {
    // if (cubit?.isClosed == true) {
    //   return;
    // }
    if (get(initialized) == null) {
      initWidget();
      await initState();
      update(initialized, true);
    }
  }

  void onStateUpdate() {}

  @override
  Widget buildWidget(BuildContext context) {
    // if (cubit?.isClosed == true) {
    //   return const SizedBox.shrink();
    // }
    checkInit();
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        if (get(initialized) != true) {
          return buildLoadingWidget(context);
        }
        return buildStatefulWidget(context);
      },
    );
  }

  Widget buildStatefulWidget(BuildContext context);

  Widget buildLoadingWidget(BuildContext context) {
    return const SizedBox.shrink();
  }
}
