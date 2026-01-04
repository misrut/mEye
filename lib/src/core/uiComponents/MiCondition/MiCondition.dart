import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiCondition extends MiStatelessWidgetDeprecated {
  final ParamDeprecated? condition;

  const MiCondition({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.condition,
  });

  bool get isNull {
    var resolveCondition = resolveParam(condition);
    if (resolveCondition is MiCondition) {
      return resolveCondition.isNull;
    }
    return resolveCondition == null;
  }

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, _) {
        var resolvedValue = resolveParam(condition);
        if (resolvedValue is Widget) {
          return resolvedValue;
        }
        return buildComponent(resolvedValue, widgetArgs ?? {}) ??
            const SizedBox.shrink();
      },
    );
  }
}
