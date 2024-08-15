import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';

class CardWithBgPageLayout extends PageLayout {
  final Param<Widget, Map<String, dynamic>>? header;
  final Param<List<Widget>, List>? body;
  final Param<double, num>? bodySpacing;
  final Param<Widget, Map<String, dynamic>>? footer;
  final Param<bool, bool>? canRefresh;
  final Param<CrossAxisAlignment, String>? crossAxisAlignment;
  final Param<MainAxisAlignment, String>? mainAxisAlignment;

  const CardWithBgPageLayout({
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
    required this.crossAxisAlignment,
    required this.mainAxisAlignment,
  });

  CardWithBgPageLayout.internal({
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
    String? crossAxisAlignment,
    String? mainAxisAlignment,
  })  : header = Param(header),
        body = Param(body),
        bodySpacing = Param(bodySpacing),
        footer = Param(footer),
        canRefresh = Param(canRefresh),
        crossAxisAlignment = Param(
          crossAxisAlignment,
          CrossAxisAlignmentHelper.get,
        ),
        mainAxisAlignment = Param(
          mainAxisAlignment,
          MainAxisAlignmentHelper.get,
        ),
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
  Widget buildWidget(BuildContext context) {
    Widget page = SafeArea(
      child: Form(
        key: cubit?.formKey,
        child: responsiveSizedBox(
          child: buildPageLayout(context),
        ),
      ),
    );
    if (bgColor?.value == 'circles') {
      return buildPageWithCircles(page);
    }
    return Container(
      color: resolveParam(bgColor) ?? resolveColor('bgColor'),
      child: page,
    );
  }

  Widget buildPageWithCircles(Widget page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Container(
              color: const Color(0xFF381E72),
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: FittedBox(
                fit: BoxFit.none,
                alignment: Alignment.center,
                child: Container(
                  margin: EdgeInsets.only(top: constraints.maxWidth * 0.1),
                  width: constraints.maxWidth * 1.1,
                  height: constraints.maxWidth * 0.95 * 1.1,
                  decoration: const ShapeDecoration(
                    color: Color(0xFF4F378A),
                    shape: OvalBorder(),
                  ),
                  child: FittedBox(
                    fit: BoxFit.none,
                    alignment: Alignment.center,
                    child: Container(
                      width: constraints.maxWidth * 0.925,
                      height: constraints.maxWidth * 0.95 * 0.925,
                      decoration: const ShapeDecoration(
                        color: Color(0xFF6750A4),
                        shape: OvalBorder(),
                      ),
                      child: FittedBox(
                        fit: BoxFit.none,
                        alignment: Alignment.center,
                        child: Container(
                          width: constraints.maxWidth * 0.75,
                          height: constraints.maxWidth * 0.95 * 0.75,
                          decoration: const ShapeDecoration(
                            color: Color(0xFF8069BF),
                            shape: OvalBorder(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              color: bgColor?.value == 'circles'
                  ? null
                  : resolveParam(bgColor) ?? resolveColor('bgColor'),
              child: page,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget buildPageLayout(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 48),
        child: Container(
          clipBehavior: Clip.antiAliasWithSaveLayer,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: resolveColor('white'),
          ),
          child: Column(
            crossAxisAlignment:
                resolveParam(crossAxisAlignment) ?? CrossAxisAlignment.center,
            mainAxisAlignment:
                resolveParam(mainAxisAlignment) ?? MainAxisAlignment.start,
            children: [
              if (body != null)
                MiColumn(
                  crossAxisAlignment: crossAxisAlignment,
                  mainAxisAlignment: mainAxisAlignment,
                  cubit: cubit,
                  children: body,
                  spacing: const Param(0, DoubleHelper.get),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
