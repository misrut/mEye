import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:misrut_core/src/core/uiComponents/MiPadding/MiPadding.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';

class DefaultPageLayout extends PageLayout {
  final Param<Widget, Map>? header;
  final Param<List<Widget>, List>? body;
  final Param<double, num>? bodySpacing;
  final Param<Widget, Map>? footer;
  final Param<bool, bool>? canRefresh;
  final Param<String, String>? layoutConfig;
  final Param<List<Widget>, List>? buttons;
  final Param<Map, Map>? floatingActionButton;
  final Param<String, String>? popRoute;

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
    required this.layoutConfig,
    required this.buttons,
    required this.floatingActionButton,
    required this.popRoute,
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
    String? layoutConfig,
    List<Widget>? buttons,
    Map? floatingActionButton,
    String? popRoute,
  })  : header = Param(header),
        body = Param(body),
        bodySpacing = Param(bodySpacing),
        footer = Param(footer),
        canRefresh = Param(canRefresh),
        layoutConfig = Param(layoutConfig),
        buttons = Param(buttons),
        floatingActionButton = Param(floatingActionButton),
        popRoute = Param(popRoute),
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
  Widget responsiveWrapper(BuildContext context, Widget page) {
    if (kIsWeb) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: page,
      );
    }
    return page;
  }

  @override
  Widget buildPageLayout(BuildContext context) {
    if ((resolveParam(canRefresh) ?? false) && !kIsWeb) {
      return WillPopScope(
        onWillPop: () async {
          if (resolveParam(popRoute) != null) {
            GoRouter.of(context).go(resolveParam(popRoute!)!);
          }
          return true;
        },
        child: scaffoldWrapper(
          context: context,
          body: LiquidPullToRefresh(
            onRefresh: () async {
              cubit?.invokeAction(action: "refresh", widgetArgs: widgetArgs);
            },
            color: resolveColor('accent'),
            backgroundColor: resolveColor('white'),
            showChildOpacityTransition: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              child: getPage(),
            ),
          ),
        ),
      );
    }
    if (!kIsWeb) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: getPage(),
      );
    }
    return getPage();
  }

  Widget scaffoldWrapper({
    required BuildContext context,
    required Widget body,
  }) {
    Map? floatingActionButton = resolveParam(this.floatingActionButton);
    dynamic floatingActionButtonAction =
        resolve(floatingActionButton?['actionName']);
    return Scaffold(
      backgroundColor: resolveColor('bgColor'),
      floatingActionButton: floatingActionButton == null
          ? null
          : FloatingActionButton(
              onPressed: floatingActionButtonAction == null
                  ? null
                  : () {
                      cubit?.invokeAction(
                          action: floatingActionButtonAction,
                          widgetArgs: widgetArgs);
                    },
              backgroundColor: resolveColor(
                  resolve(floatingActionButton['color']) ?? 'primary'),
              shape: const CircleBorder(),
              child: Icon(
                IconDataHelper.get(resolve(floatingActionButton['icon'])),
                size: resolve(floatingActionButton['size']) ?? 28,
              ),
            ),
      body: body,
    );
  }

  Widget getPage() {
    return Column(
      children: [
        resolveParam(header) ?? const SizedBox.shrink(),
        const SizedBox(height: 8),
        if (body != null)
          MiPadding(
            cubit: cubit,
            widgetArgs: widgetArgs,
            padding: padding ?? const Param([20, 0], EdgeInsetsHelper.get),
            child: Param(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MiColumn(
                    cubit: cubit,
                    children: body,
                    spacing: bodySpacing ?? const Param(20, DoubleHelper.get),
                    layoutConfig: layoutConfig ?? const Param('3-1'),
                  ),
                  SizedBox(height: resolveParam(bodySpacing) ?? 20),
                  MiColumn(
                    cubit: cubit,
                    children: buttons,
                    spacing: bodySpacing ?? const Param(20, DoubleHelper.get),
                    layoutConfig: layoutConfig ?? const Param('1'),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
