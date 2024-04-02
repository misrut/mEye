import 'package:flutter/material.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:misrut_core/src/core/uiComponents/MiPadding/MiPadding.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';

class DefaultPageLayout extends PageLayout {
  final Param<Widget, Map<String, dynamic>>? header;
  final Param<List<Widget>, List>? body;
  final Param<double, num>? bodySpacing;
  final Param<Widget, Map<String, dynamic>>? footer;
  final Param<bool, bool>? canRefresh;

  const DefaultPageLayout({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.bgColor,
    required this.header,
    required this.body,
    required this.bodySpacing,
    required this.footer,
    required this.canRefresh,
  });

  DefaultPageLayout.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? bgColor,
    Widget? header,
    List<Widget>? body,
    double? bodySpacing,
    Widget? footer,
    bool? canRefresh,
  })  : header = Param(header),
        body = Param(body),
        bodySpacing = Param(bodySpacing),
        footer = Param(footer),
        canRefresh = Param(canRefresh),
        super(
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
          bgColor: Param(bgColor, cubit?.themeRepository.helper.get),
        );

  @override
  Widget buildPageLayout(BuildContext context) {
    Widget page = SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          resolveParam(header) ?? const SizedBox.shrink(),
          const SizedBox(height: 8),
          if (body != null)
            MiPadding(
              cubit: cubit,
              widgetArgs: widgetArgs,
              padding: padding ?? const Param([20, 0], EdgeInsetsHelper.get),
              child: Param(
                MiColumn(
                  cubit: cubit,
                  children: body,
                  spacing: bodySpacing ?? const Param(20, DoubleHelper.get),
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
    if (resolveParam(canRefresh) ?? false) {
      return LiquidPullToRefresh(
        onRefresh: () async {
          cubit?.invokeAction(action: "refresh", widgetArgs: widgetArgs);
        },
        color: resolveColor('accent'),
        backgroundColor: resolveColor('white'),
        showChildOpacityTransition: false,
        child: page,
      );
    }
    return page;
  }
}
