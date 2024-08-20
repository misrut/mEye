import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

abstract class PageLayout extends MiStatelessWidget {
  final Param<Color, String>? bgColor;

  const PageLayout({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.bgColor,
  });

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

  Widget responsiveSizedBox({required Widget child}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double width = constraints.maxWidth;
        double breakpointWidth = width;
        for (int i = visualBreakpoints.length - 1; i >= 0; i--) {
          double breakpoint = visualBreakpoints[i];
          if (width > breakpoint) {
            breakpointWidth = breakpoint;
            break;
          }
        }
        return Align(
          alignment: pageAlignment,
          child: SizedBox(
            width: breakpointWidth,
            child: child,
          ),
        );
      },
    );
  }

  Widget buildPageLayout(BuildContext context);
}
