import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiButton.dart';
import 'package:meye/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:meye/src/features/list/ui/NestedListPageLayout/NestedListPageLayout.dart';

class OrderingPageLayout extends NestedListPageLayout {
  final Param<dynamic, dynamic> pageConfig = const Param('pageConfig');
  final GlobalKey _orderSummaryKey = GlobalKey();

  @override
  Param<Color, String> get bgColor =>
      const Param('bgColor', defaultValue: "white");
  final Param<dynamic, dynamic> categoryNameKey =
      const Param('categoryNameKey');

  static const String componentName = 'orderingPageLayout';
  static const String typeValue = 'ordering';

  @override
  String get getComponentName => componentName;

  OrderingPageLayout({
    super.key,
    required super.componentConfig,
    required GlobalKey orderSummaryKey,
    required double orderSummaryHeight,
  });

  OrderingPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  // @override
  // List<double> get visualBreakpoints => [600, 768];

  // @override
  // double getPageBodyWidth(double maxWidth) {
  //   double pageBodyWidth = maxWidth;
  //   for (int i = visualBreakpoints.length - 1; i >= 0; i--) {
  //     double breakpoint = visualBreakpoints[i];
  //     if (maxWidth > breakpoint) {
  //       pageBodyWidth = breakpoint;
  //       break;
  //     }
  //   }
  //   return pageBodyWidth;
  // }

  @override
  double get bottomPadding {
    final double width = MediaQuery.sizeOf(cubit!.context).width;
    if (DrawerRepository.usePermanentSidebar(
        ResponsiveBuilder.getLayoutType(width))) {
      return 40;
    }
    return 600;
  }

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = ResponsiveBuilder.getLayoutType(constraints.maxWidth);
        final dynamic resolvedPageConfig = resolveParam(pageConfig);
        if (layout == LayoutType.compact ||
            resolvedPageConfig == null ||
            resolvedPageConfig['orderSummaryConfig'] == null) {
          return page;
        }
        final Widget pane = _buildOrderSummaryPane(
          resolvedPageConfig['orderSummaryConfig']['body'],
          resolvedPageConfig['completeAction'],
          _paneWidthFor(layout),
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: page),
            pane,
          ],
        );
      },
    );
  }

  double _paneWidthFor(LayoutType layout) {
    switch (layout) {
      case LayoutType.medium:
        return 260;
      case LayoutType.expanded:
        return 320;
      case LayoutType.large:
      case LayoutType.extraLarge:
        return 380;
      default:
        return 380;
    }
  }

  @override
  List<Widget> buildPopups({
    required BuildContext context,
    required MiState state,
    required BoxConstraints constraints,
  }) {
    final layout = ResponsiveBuilder.getLayoutType(constraints.maxWidth);
    if (layout != LayoutType.compact) {
      return [];
    }
    dynamic resolvedPageConfig = resolveParam(pageConfig);
    return [
      // Order Summary with key for height measurement
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          key: _orderSummaryKey,
          constraints: BoxConstraints(
            maxHeight:
                constraints.maxHeight * 0.5, // Max 50% of screen
          ),
          child: _buildOrderSummary(
              resolvedPageConfig['orderSummaryConfig']['body'],
              resolvedPageConfig['completeAction']),
        ),
      ),
    ];
  }

  Widget _buildOrderSummary(Map body, dynamic actionName) {
    return Container(
      decoration: BoxDecoration(
        color: resolveColor('surface'),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(27),
        ),
        border: Border.all(
          color: resolveColor('surfaceContainerHigh') ?? Colors.grey,
        ),
      ),
      child: _buildOrderSummaryContent(body, actionName),
    );
  }

  Widget _buildOrderSummaryPane(Map body, dynamic actionName, double width) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: resolveColor('surface'),
        border: Border.all(
          color: resolveColor('surfaceContainerHigh') ?? Colors.grey,
        ),
      ),
      child: _buildOrderSummaryContent(body, actionName),
    );
  }

  Widget _buildOrderSummaryContent(Map body, dynamic actionName) {
    return SingleChildScrollView(
      // controller: scrollController,
      child: Column(
        children: [
          Container(
            height: 40,
            width: double.infinity,
            decoration: BoxDecoration(
              color: resolveColor('primary98'),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  MiIcon.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    icon: "receipt_long_rounded",
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  MiText.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    text: "Order",
                    style: "titleSmall",
                  ),
                  const Spacer(),
                  if (cubit?.getData(
                          key: "\${cartBaseData.ITEMS.length}",
                          widgetArgs: widgetArgs) >
                      0)
                    GestureDetector(
                      onTap: () {
                        cubit?.invokeAction(action: [
                          {
                            "condition": [
                              "isNotEmpty",
                              "\${cartBaseData.ITEMS}"
                            ],
                            "true": [
                              {
                                "actionType": "syncCartToOrderBaseData"
                              },
                              {
                                "actionType": "apiCall",
                                "path": "/gl",
                                "stateKey": "\${invoiceHTML}",
                                "innerKey": "\${DATA}",
                                "apiWorkflow": "order",
                                "apiAction": "getKOTHTML",
                                "data": {
                                  "ORDER_ID": "\${cartBaseData.CUST_ORDER_ID}"
                                }
                              },
                              {
                                "actionType": "openWebView",
                                "html": "\${invoiceHTML}"
                              }
                            ],
                            "false": {
                              "actionType": "showPopup",
                              "popup": {
                                "title": "Empty Order",
                                "bodyText":
                                    "Please add items to the order before printing the KOT.",
                                "cancelButtonLabel": "Ok!",
                                "cancelButtonColor": "green"
                              }
                            }
                          }
                        ], widgetArgs: widgetArgs);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: resolveColor('tertiary'),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            MiText.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              text: "KOT",
                              style: "titleSmall",
                            ),
                            const SizedBox(width: 4),
                            MiIcon.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              icon: "print",
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                buildComponent(body) ?? const SizedBox.shrink(),
                MiButton.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  label: "Continue",
                  large: true,
                  actionName: actionName,
                  type: "filled",
                  color: "brandPink",
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
