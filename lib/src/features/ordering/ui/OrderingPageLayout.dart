import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiButton/MiButton.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiListView/MiListView.dart';
import 'package:misrut_core/src/core/uiComponents/MiSearchField/MiSearchField.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/features/default/ui/MiHeader/MiHeader.dart';
import 'package:misrut_core/src/features/ordering/cubit/OrderingCubit.dart';

class OrderingPageLayout extends PageLayout {
  final Param<dynamic, dynamic> pageConfig = const Param('pageConfig');
  final GlobalKey _orderSummaryKey = GlobalKey();
  final double _orderSummaryHeight = 200.0; 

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

  @override
  List<double> get visualBreakpoints => [600, 768];

  @override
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

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    return ResponsiveBuilder(
      builder: (context, constraints, layout) {
        if (layout == LayoutType.compact || layout == LayoutType.medium) {
          return page;
        } else {
          return Row(
            children: [
              Flexible(
                child: page,
              ),
            ],
          );
        }
      },
    );
  }

  @override
  Widget buildPageLayout(BuildContext context) {
    dynamic resolvedPageConfig = resolveParam(pageConfig);
    return Scaffold(
      backgroundColor: Colors.white,
      // bottomSheet: _buildOrderSummary(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
            height: constraints.maxHeight,
            width: constraints.maxWidth,
            child: BlocBuilder<OrderingCubit, MiState>(
              bloc: cubit as OrderingCubit,
              builder: (context, state) {
                return Stack(
                  children: [
                    SizedBox(
                      height: constraints.maxHeight,
                      width: constraints.maxWidth,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            MiHeader.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              actions: const [],
                              leading: const {
                                "component": "backButton",
                              },
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Column(
                                children: [
                                  MiSearchField.internal(
                                    cubit: cubit,
                                    widgetArgs: widgetArgs,
                                    label: "Search for item. eg Pizza",
                                    labelBehavior: "hide",
                                    props: const [
                                      "ITEM_NAME",
                                      "ITEM_CODE",
                                      "ITEM_DESC"
                                    ],
                                    listKey: "\${itemResponse.DATA.ITEMS}",
                                    nestedListKey: "\${ITEMS}",
                                    nestedProps: const [
                                      "ITEM_NAME",
                                      "ITEM_CODE",
                                      "ITEM_DESC"
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  MiListView.internal(
                                    cubit: cubit,
                                    widgetArgs: widgetArgs,
                                    listKey: "\${itemResponse.DATA.ITEMS}",
                                    searchable: true,
                                    childComponent: const {
                                      "component": "groupCard",
                                      "listKey": "\${ITEMS}",
                                      "title": "\${CAT_NAME}",
                                      "titleSize": 20,
                                      "searchable": true,
                                      "childComponent": {
                                        "component": "smallCard",
                                        "line1": "\${ITEM_NAME}",
                                        "line2": "\${ITEM_DESC}",
                                        "image": "\${ITEM_PHOTO_PATH}",
                                        "button1": {
                                          "component": "quantityButton",
                                          "quantityKey": "\${ITEM_QTY}",
                                          "onIncrement": {
                                            "condition": [
                                              "notEqualsTo",
                                              "\${selected}",
                                              true
                                            ],
                                            "true": [
                                              "selectItem",
                                              "save",
                                              "updateOrderMerchant"
                                            ],
                                          },
                                          "onDecrement": {
                                            "condition": [
                                              "equalsTo",
                                              "\${ITEM_QTY}",
                                              1
                                            ],
                                            "true": [
                                              "selectItem",
                                              "save",
                                              "updateOrderMerchant"
                                            ],
                                          },
                                        },
                                      },
                                    },
                                    layoutConfig: "1",
                                  ),
                                  // _buildOrderSummary(),
                                  // Dynamic bottom padding based on order summary height
                                  SizedBox(height: _orderSummaryHeight + 200),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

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
                  ],
                );
              },
            ),
          );
        },
      ),
    );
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
      child: SingleChildScrollView(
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
                      text: "Order Summary",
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
                                text: "Print KOT",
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
      ),
    );
  }
}
