import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/FontWeight.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/theme/theme.dart';

class MiHeader extends MiStatelessWidget {
  final Param<Widget, Map> leading =
      const Param('leading', requiresBuild: true);
  final Param<String, String> title = const Param('title');
  final Param<List, List> actions = const Param('actions', requiresBuild: true);
  final Param<Widget, Map> searchBar =
      const Param('searchBar', requiresBuild: true);
  final Param<String, String> popRoute = const Param('popRoute');
  final Param<int, num> titleSize = const Param('titleSize', defaultValue: 24);
  final Param<FontWeight, int> titleWeight = const Param(
    'titleWeight',
    helper: FontWeightHelper.get,
    defaultValue: 900,
  );
  final Param<Color, String> titleColor = const Param(
    'titleColor',
    defaultValue: 'black',
  );
  final Param<String, String> titleStyle = const Param('titleStyle');
  final Param<String, String> titleCasing = const Param('titleCasing');

  static const String componentName = 'header';
  @override
  String get getComponentName => componentName;

  const MiHeader({
    super.key,
    required super.componentConfig,
  });

  const MiHeader.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiHeader.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? title,
    List? actions,
    dynamic leading,
    String? popRoute,
    int? titleSize,
    FontWeight? titleWeight,
    Color? titleColor,
    String? titleStyle,
    String? titleCasing,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              'title': title,
              'actions': actions,
              'leading': leading,
              'popRoute': popRoute,
              'titleSize': titleSize,
              'titleWeight': titleWeight,
              'titleColor': titleColor,
              'titleStyle': titleStyle,
              'titleCasing': titleCasing,
            },
          ),
        );

  @override
  Widget buildWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 54,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                buildLeadingButton(
                  context,
                ),
                const SizedBox(width: 6),
                // MiText(
                //   // text: title,
                //   // margin: const Param([20, 0], EdgeInsetsHelper.get),
                //   // size: const Param(24, DoubleHelper.get),
                //   // weight: const Param(800, FontWeightHelper.get),
                //   // color: Param('t1', cubit?.themeRepository.helper.get),
                //   componentConfig: componentConfig.copyWith(
                //     config: {
                //       'text': resolveParam(title),
                //       'size': resolveParam(titleSize),
                //       'weight': resolveParam(titleWeight),
                //       'color': resolveParam(titleColor),
                //       'style': resolveParam(titleStyle),
                //       'casing': resolveParam(titleCasing),
                //     },
                //   ),
                // ),
                const SizedBox(width: 6),
                // const SizedBox(
                //   height: 48,
                //   width: 48,
                //   // child: resolveParam(leading),
                // ),
                const Spacer(),
                SizedBox(
                  height: 54,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: (resolveParam(actions) ?? [])
                        .whereType<Widget>()
                        .toList(),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const SizedBox(height: 4),
          MiText(
            // text: title,
            // margin: const Param([20, 0], EdgeInsetsHelper.get),
            // size: const Param(24, DoubleHelper.get),
            // weight: const Param(800, FontWeightHelper.get),
            // color: Param('t1', cubit?.themeRepository.helper.get),
            componentConfig: componentConfig.copyWith(
              config: {
                'text': resolveParam(title),
                'margin': [20, 0],
                'size': resolveParam(titleSize),
                'weight': resolveParam(titleWeight),
                'color': resolveParam(titleColor),
                'style': resolveParam(titleStyle),
                'casing': resolveParam(titleCasing),
              },
            ),
          )
        ],
      ),
    );
  }

  Widget buildLeadingButton(BuildContext context) {
    if (resolveParam(leading) != null) {
      return SizedBox(
        height: 54,
        width: 54,
        child: resolveParam(leading),
      );
    }
    bool canPop = GoRouter.of(context).canPop();
    var resolvedBackButtonRoute = resolveParam(popRoute);
    if (canPop == true || resolvedBackButtonRoute != null) {
      return Container(
        height: 40,
        padding: const EdgeInsets.only(left: 18, right: 12),
        child: InkWell(
          child: Icon(
            Icons.arrow_back_ios,
            size: 22,
            color: CustomTheme.t1,
          ),
          onTap: () {
            if (resolvedBackButtonRoute == null) {
              GoRouter.of(context).pop();
            } else {
              GoRouter.of(context).go(resolvedBackButtonRoute);
            }
          },
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
