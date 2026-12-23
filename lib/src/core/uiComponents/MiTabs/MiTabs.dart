import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
class MiTabs extends MiStatelessWidget {
  final Param<List, List> tabs = const Param('tabs');
  final Param<dynamic, String> valueKey = const Param('valueKey');
  final Param<dynamic, dynamic> initialValue = const Param('initialValue');
  final Param<dynamic, dynamic> onChangedAction =
      const Param('onChangedAction');
  final Param<bool, bool> expand = const Param('expand');
  final Param<double, num> labelFontSize =
      const Param('labelFontSize', helper: DoubleHelper.get);
  static const String componentName = 'tabs';
  @override
  String get getComponentName => componentName;

  const MiTabs({
    super.key,
    required super.componentConfig,
  });

  const MiTabs.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiTabs.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    List? tabs,
    int? selectedIndex,
    int? initialIndex,
    double? labelFontSize,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              "color": color,
              "width": width,
              "height": height,
              "padding": padding,
              "margin": margin,
              "alignment": alignment,
              "tabs": tabs,
              "selectedIndex": selectedIndex,
              "initialIndex": initialIndex,
              "labelFontSize": labelFontSize,
            },
          ),
        );

  @override
  Widget? buildWidget(BuildContext context) {
    List<Map> resolvedTabs = resolveParam(tabs)?.cast<Map>() ?? [];
    dynamic resolvedInitialValue = resolveParam(initialValue);
    dynamic resolvedSelectedValue =
        resolveParam(valueKey) ?? resolvedInitialValue;
    return Container(
      decoration: BoxDecoration(
        color: resolveColor('surfaceContainer'),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.all(4),
      child: Row(
        mainAxisSize: (resolveParam(expand) ?? false) ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (var i = 0; i < resolvedTabs.length; i++)
            if (resolveParam(expand) ?? false)
              Expanded(
                child: _buildTab(i, resolvedTabs[i], resolvedSelectedValue),
              )
            else
              _buildTab(i, resolvedTabs[i], resolvedSelectedValue),
        ],
      ),
    );
  }

  Widget _buildTab(int index, Map tab, dynamic resolvedSelectedValue) {
    bool isSelected = resolvedSelectedValue == tab["value"];
    return GestureDetector(
      onTap: () {
        cubit?.invokeAction(
          action: [
            {
              "actionType": "updateData",
              "key": getRawValue(valueKey),
              "value": tab["value"],
            },
            resolveParam(onChangedAction),
          ],
          widgetArgs: widgetArgs,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? resolveColor('white')
              : null,
          borderRadius: BorderRadius.circular(6),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        alignment: Alignment.center,
        child: Text(
          tab['label'],
          style: TextStyle(
            color: isSelected
                ? resolveColor('onSurface')
                : resolveColor('onSurfaceVariant'),
            fontSize: resolveParam(labelFontSize) ?? 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
