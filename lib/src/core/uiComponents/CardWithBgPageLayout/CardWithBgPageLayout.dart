import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/CrossAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/MainAxisAlignmentHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';

class CardWithBgPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<List<Widget>, List> body =
      const Param('body', requiresBuild: true);
  final Param<double, num> bodySpacing =
      const Param('bodySpacing', helper: DoubleHelper.get);
  final Param<Widget, Map> footer = const Param('footer', requiresBuild: true);
  final Param<bool, bool> canRefresh = const Param('canRefresh');
  final Param<CrossAxisAlignment, String> crossAxisAlignment =
      const Param('crossAxisAlignment', helper: CrossAxisAlignmentHelper.get);
  final Param<MainAxisAlignment, String> mainAxisAlignment =
      const Param('mainAxisAlignment', helper: MainAxisAlignmentHelper.get);
  final Param<String, String> layoutConfig = const Param('layoutConfig');

  static const String componentName = 'cardWithBgPageLayout';
  static const String typeValue = 'cardWithBg';
  @override
  String get getComponentName => componentName;

  const CardWithBgPageLayout({
    super.key,
    required super.componentConfig,
  });

  const CardWithBgPageLayout.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  @override
  Widget buildWidget(BuildContext context) {
    Widget page = SafeArea(
      child: Form(
        key: cubit?.formKey,
        child: responsiveSizedBox(
          child: buildPageLayout(context, cubit!.state),
        ),
      ),
    );
    if (getRawValue(bgColor) == 'circles') {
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
              color: getRawValue(bgColor) == 'circles'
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
  Widget buildPageLayout(BuildContext context, MiState state) {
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
              if (resolveParam(body) != null)
                MiColumn.builder(componentConfig.copyWith(
                  config: {
                    "children": resolveParam(body),
                    "spacing": resolveParam(bodySpacing) ?? 20,
                    "crossAxisAlignment": resolveParam(crossAxisAlignment),
                    "mainAxisAlignment": resolveParam(mainAxisAlignment),
                    "layoutConfig": resolveParam(layoutConfig) ?? '3-1',
                  },
                )),
            ],
          ),
        ),
      ),
    );
  }
}
