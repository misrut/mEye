import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';

class DefaultPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<List, List> body = const Param('body', requiresBuild: true);
  final Param<double, num> bodySpacing =
      const Param('bodySpacing', helper: DoubleHelper.get);
  final Param<Widget, Map> footer = const Param('footer', requiresBuild: true);
  final Param<bool, bool> canRefresh = const Param('canRefresh');
  final Param<String, String> layoutConfig = const Param('layoutConfig');
  final Param<List, List> buttons = const Param('buttons', requiresBuild: true);
  final Param<Map, Map> floatingActionButton =
      const Param('floatingActionButton');
  final Param<String, String> popRoute = const Param('popRoute');

  static const String componentName = 'defaultPageLayout';
  static const String typeValue = 'default';
  @override
  String get getComponentName => componentName;

  const DefaultPageLayout({
    super.key,
    required super.componentConfig,
  });

  const DefaultPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  DefaultPageLayout.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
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
              "bgColor": bgColor,
              "header": header,
              "body": body,
              "bodySpacing": bodySpacing,
              "footer": footer,
              "canRefresh": canRefresh,
              "layoutConfig": layoutConfig,
              "buttons": buttons,
              "floatingActionButton": floatingActionButton,
              "popRoute": popRoute,
            },
          ),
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
    return WillPopScope(
      onWillPop: () async {
        if (resolveParam(popRoute) != null) {
          GoRouter.of(context).go(resolveParam(popRoute)!);
        }
        return true;
      },
      child: Builder(
        builder: (context) {
          if ((resolveParam(canRefresh) ?? false) && !kIsWeb) {
            return scaffoldWrapper(
              context: context,
              body: LiquidPullToRefresh(
                onRefresh: () async {
                  cubit?.invokeAction(
                      action: "refresh", widgetArgs: widgetArgs);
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
            );
          }
          if (!kIsWeb) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: scaffoldWrapper(
                context: context,
                body: getPage(),
              ),
            );
          }
          return scaffoldWrapper(
            context: context,
            body: getPage(),
          );
        },
      ),
    );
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
        if (resolveParam(body) != null)
          Padding(
            padding: resolveParam(padding) ??
                const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                MiColumn.builder(componentConfig.copyWith(
                  config: {
                    "children": resolveParam(body),
                    "spacing": resolveParam(bodySpacing) ?? 20,
                    "layoutConfig": resolveParam(layoutConfig) ?? '3-1',
                  },
                )),
                SizedBox(height: resolveParam(bodySpacing) ?? 20),
                Column(
                  children: (resolveParam(buttons))?.cast<Widget>() ?? [],
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
