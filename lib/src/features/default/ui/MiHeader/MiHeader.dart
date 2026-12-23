import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/FontWeight.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:go_router/go_router.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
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
  final Param<String, String> titleAlignment = const Param('titleAlignment');
  final Param<String, String> subtitle = const Param('subtitle');
  final Param<int, num> subtitleSize =
      const Param('subtitleSize', defaultValue: 12);
  final Param<FontWeight, int> subtitleWeight = const Param(
    'subtitleWeight',
    helper: FontWeightHelper.get,
    defaultValue: 400,
  );
  final Param<Color, String> subtitleColor = const Param(
    'subtitleColor',
    defaultValue: 'grey',
  );
  final Param<String, String> subtitleStyle = const Param('subtitleStyle');
  final Param<String, String> subtitleCasing = const Param('subtitleCasing');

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
    String? titleAlignment,
    String? subtitle,
    int? subtitleSize,
    FontWeight? subtitleWeight,
    Color? subtitleColor,
    String? subtitleStyle,
    String? subtitleCasing,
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
              'titleAlignment': titleAlignment,
              'subtitle': subtitle,
              'subtitleSize': subtitleSize,
              'subtitleWeight': subtitleWeight,
              'subtitleColor': subtitleColor,
              'subtitleStyle': subtitleStyle,
              'subtitleCasing': subtitleCasing,
            },
          ),
        );

  bool get _isTitleAlignmentCenter {
    final resolved =
        (resolveParam(titleAlignment) ?? '').toLowerCase();
    return resolved == 'centre' || resolved == 'center';
  }

  Widget _buildTitleWidget() {
    final hasSubtitle = resolveParam(subtitle) != null;
    final titleWidget = MiText(
      componentConfig: componentConfig.copyWith(
        config: {
          'text': resolveParam(title),
          'margin': [0, 0],
          'size': resolveParam(titleSize),
          'weight': resolveParam(titleWeight),
          'color': resolveParam(titleColor),
          'style': resolveParam(titleStyle),
          'casing': resolveParam(titleCasing),
        },
      ),
    );

    if (!hasSubtitle) {
      return titleWidget;
    }

    final subtitleWidget = MiText(
      componentConfig: componentConfig.copyWith(
        config: {
          'text': resolveParam(subtitle),
          'margin': [0, 0],
          'size': resolveParam(subtitleSize),
          'weight': resolveParam(subtitleWeight),
          'color': resolveParam(subtitleColor),
          'style': resolveParam(subtitleStyle),
          'casing': resolveParam(subtitleCasing),
        },
      ),
    );

    return Column(
      crossAxisAlignment: _isTitleAlignmentCenter
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        titleWidget,
        subtitleWidget,
      ],
    );
  }

  @override
  Widget buildWidget(BuildContext context) {
    final hasTitle = resolveParam(title) != null;
    final useStackForCenterTitle =
        hasTitle && _isTitleAlignmentCenter;

    return Container(
      height: 54,
      padding: const EdgeInsets.only(left: 12, right: 20),
      child: useStackForCenterTitle
          ? Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    buildLeadingButton(context),
                    const SizedBox(width: 8),
                    const Spacer(),
                    const SizedBox(width: 16),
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
                  ],
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(child: _buildTitleWidget()),
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                buildLeadingButton(context),
                const SizedBox(width: 8),
                if (resolveParam(searchBar) != null && !hasTitle)
                  Flexible(
                    child: resolveParam(searchBar)!,
                  ),
                if (hasTitle) _buildTitleSection(),
                if (resolveParam(searchBar) == null && !hasTitle)
                  const Spacer(),
                const SizedBox(width: 16),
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
              ],
            ),
    );
  }

  Widget _buildTitleSection() {
    return Expanded(child: _buildTitleWidget());
  }

  Widget buildLeadingButton(BuildContext context) {
    if (resolveParam(leading) != null) {
      return SizedBox(
        height: 54,
        child: resolveParam(leading),
      );
    }
    bool canPop = GoRouter.of(context).canPop();
    var resolvedBackButtonRoute = resolveParam(popRoute);
    if (canPop == true || resolvedBackButtonRoute != null) {
      return Container(
        height: 54,
        padding: const EdgeInsets.only(left: 8, right: 8),
        child: InkWell(
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 22,
            color: resolveColor('primary'),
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
