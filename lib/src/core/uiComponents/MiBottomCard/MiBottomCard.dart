import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/theme/theme.dart';

class MiBottomCard extends MiStatelessWidget {
  final Param<Map, Map> childComponent = const Param('childComponent');
  static final DraggableScrollableController _scrollController =
      DraggableScrollableController();

  const MiBottomCard({
    super.key,
    required super.componentConfig,
  });

  static const String componentName = 'bottomCard';
  @override
  String get getComponentName => componentName;

  const MiBottomCard.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiBottomCard.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? childComponent,
  })  : super(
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
        "childComponent": childComponent,
      },
    ),
  );

  @override
  Widget buildWidget(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _scrollController,
      minChildSize: 0.2,
      initialChildSize: 0.3,
      maxChildSize: 0.45,
      snap: false,
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: resolveColor('surface'),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(27),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                _buildBottomCard(
                  childComponent: resolveParam(childComponent),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomCard({
    Map? childComponent,
  }) {
    return buildComponent(childComponent ?? {}, widgetArgs) ?? const SizedBox.shrink();
    // return LayoutBuilder(
    //   builder: (context, constraints) {
    //     return 
    //       child: buildComponent(childComponent ?? {}, widgetArgs),
    //     );
    //   }
    // );
  }
}
