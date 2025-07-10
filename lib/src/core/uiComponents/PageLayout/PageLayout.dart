import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayout.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/MapPageLayout.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/features/chat/ui/ChatPageLayout/ChatPageLayout.dart';
import 'package:misrut_core/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart';
import 'package:misrut_core/src/features/ordering/ui/OrderingPageLayout.dart';

abstract class PageLayout extends MiStatelessWidget {
  final Param<Color, String> bgColor = const Param('bgColor');

  static const String componentName = 'page';
  static const String typeKey = 'pageLayout';
  @override
  String get getComponentName => componentName;

  const PageLayout({
    super.key,
    required super.componentConfig,
  });

  factory PageLayout.builder(ComponentConfig componentConfig, {Key? key}) {
    return switch (componentConfig.config?[typeKey]) {
      DefaultPageLayout.typeValue =>
        DefaultPageLayout.builder(componentConfig, key: key),
      CardWithBgPageLayout.typeValue =>
        CardWithBgPageLayout.builder(componentConfig, key: key),
      MapPageLayout.typeValue =>
        MapPageLayout.builder(componentConfig, key: key),
      ChatPageLayout.typeValue =>
        ChatPageLayout.builder(componentConfig, key: key),
      OrderingPageLayout.typeValue =>
        OrderingPageLayout.builder(componentConfig, key: key),
      _ => throw MiException(errorCode: 'Invalid Type'),
      // case ChatPageLayoutBuilder.typeValue:
      //   component['component'] = ChatPageLayoutBuilder.componentName;
      //   return factory.resolve(component, cubit, widgetArgs);
      // case CardWithBgPageLayoutBuilder.typeValue:
      //   component['component'] = CardWithBgPageLayoutBuilder.componentName;
      //   return factory.resolve(component, cubit, widgetArgs);
      // case MapPageLayoutBuilder.typeValue:
      //   component['component'] = MapPageLayoutBuilder.componentName;
      //   return factory.resolve(component, cubit, widgetArgs);
      // default:
      //   return const SizedBox.shrink();
    };
  }

  @override
  Widget buildWidget(BuildContext context) {
    return Container(
      color: resolveParam(bgColor) ?? resolveColor('bgColor'),
      child: SafeArea(
        child: Form(
          key: cubit?.formKey,
          child: responsiveWrapper(
            context,
            responsiveSizedBox(
              child: buildPageLayout(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget responsiveWrapper(BuildContext context, Widget page) {
    return page;
  }

  List<double> get visualBreakpoints =>
      [600, 720, 840, 960, 1080, 1200, 1400, 1600];

  Alignment get pageAlignment => Alignment.topCenter;

  double getPageBodyWidth(double maxWidth) {
    double pageBodyWidth = maxWidth;
    for (int i = visualBreakpoints.length - 1; i >= 0; i--) {
      double breakpoint = visualBreakpoints[i];
      if (maxWidth > breakpoint) {
        pageBodyWidth = breakpoint;
        break;
      }
    }
    return pageBodyWidth;
  }

  Widget responsiveSizedBox({required Widget child}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double pageBodyWidth = getPageBodyWidth(constraints.maxWidth);
        return Align(
          alignment: pageAlignment,
          child: SizedBox(
            width: pageBodyWidth,
            child: child,
          ),
        );
      },
    );
  }

  Widget buildPageLayout(BuildContext context);
}
