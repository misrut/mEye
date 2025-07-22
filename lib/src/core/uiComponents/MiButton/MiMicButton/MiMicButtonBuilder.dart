import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

import 'MiMicButton.dart';

@Deprecated(
    "Use MiMicButton.builder instead. This class will be removed by the end of February 2025")
class MiMicButtonBuilder implements IMiWidgetBuilder {
  static const String componentName = 'micButton';

  const MiMicButtonBuilder();

  @override
  Widget? build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiMicButton(
      componentConfig: ComponentConfig(
        cubit: cubit,
        widgetArgs: widgetArgs,
        config: {
          'padding': component['padding'],
          'margin': component['margin'],
          'alignment': component['alignment'],
          'height': component['height'],
          'width': component['width'],
          'backgroundColor': component['backgroundColor'],
          'color': component['buttonColor'],
          'action': component['actionName'],
          'iconColor': component['iconColor'],
          'base64ReturnKey': component['base64ReturnKey'],
          'showOverlay': component['showOverlay'],
          'showMicButtonApiLoader': component['showMicButtonApiLoader'],
        },
      ),
    );
  }
}
