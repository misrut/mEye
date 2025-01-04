import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/FontWeight.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/theme/theme.dart';

class MiHeader extends MiStatelessWidget {
  final Param<Widget, Map>? leading;
  final Param<String, String>? title;
  final Param<List, List>? actions;
  final Param<Widget, Map>? searchBar;
  final Param<String, String>? popRoute;

  const MiHeader({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.leading,
    required this.title,
    required this.actions,
    required this.searchBar,
    required this.popRoute,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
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
                // resolveParam(title) ?? const SizedBox.shrink(),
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
            cubit: cubit,
            widgetArgs: widgetArgs,
            text: title,
            margin: const Param([20, 0], EdgeInsetsHelper.get),
            size: const Param(24, DoubleHelper.get),
            weight: const Param(800, FontWeightHelper.get),
            color: Param('t1', cubit?.themeRepository.helper.get),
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
