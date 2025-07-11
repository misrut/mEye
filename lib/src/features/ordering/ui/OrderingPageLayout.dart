import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiBottomCard/MiBottomCard.dart';
import 'package:misrut_core/src/core/uiComponents/MiGroupCard/MiGroupCard.dart';
import 'package:misrut_core/src/core/uiComponents/MiListView/MiListView.dart';
import 'package:misrut_core/src/core/uiComponents/MiSearchField/MiSearchField.dart';
import 'package:misrut_core/src/core/uiComponents/MiSmallCard/MiSmallCard.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/features/default/ui/MiHeader/MiHeader.dart';
import 'package:misrut_core/src/features/ordering/cubit/OrderingCubit.dart';

class OrderingPageLayout extends PageLayout {
  final Param<dynamic, dynamic> pageConfig = const Param('pageConfig');

  @override
  Param<Color, String> get bgColor =>
      const Param('bgColor', defaultValue: "white");
  final Param<dynamic, dynamic> categoryNameKey =
      const Param('categoryNameKey');

  static const String componentName = 'orderingPageLayout';
  static const String typeValue = 'ordering';

  @override
  String get getComponentName => componentName;

  const OrderingPageLayout({
    super.key,
    required super.componentConfig,
  });

  const OrderingPageLayout.builder(ComponentConfig componentConfig, {super.key})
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
                                            "true": ["selectItem", "save"],
                                          },
                                          "onDecrement": {
                                            "condition": [
                                              "equalsTo",
                                              "\${ITEM_QTY}",
                                              1
                                            ],
                                            "true": "selectItem",
                                          },
                                        },
                                      },
                                    },
                                    layoutConfig: "1",
                                  ),
                                  // _buildOrderSummary(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildOrderSummary(
                        resolvedPageConfig['orderSummaryConfig']['body'],
                        resolvedPageConfig['completeAction']),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: MiText.internal(
        cubit: cubit,
        widgetArgs: widgetArgs,
        text: "CATEGORY",
        style: "headlineMedium",
        color: "brandPink",
      ),
    );
  }

  // final Map itemJsonConfig = {
  //   "itemNameKey" : "ITEM_NAME",
  //   "itemPriceKey" : "ITEM_PRICE",
  //   "itemDescriptionKey" : "ITEM_DESCRIPTION",
  //   "itemImageKey" : "ITEM_IMAGE",
  //
  // };

  Widget _buildMenuItem(String itemName, String itemPrice) {
    return MiSmallCard.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      line1: "Item 1",
      line2: "Item Description",
      button1: const {
        "component": "button",
        "type": "outlined",
        "color": "brandPink",
        "label": "Add",
        "icon": "add",
        "actionName": "add"
      },
      action: const {
        "actionType": "navigate",
        "navigationType": "push",
        "pageName": "productDetails",
        "pageArgs": {"productId": "123"}
      },
      borderRadius: 12,
      borderWidth: 1,
      borderColor: "surfaceContainerHigh",
    );
  }

  Widget _buildOrderSummary() {
    Map body = {
      "component": "text",
      "text": "Order Summary",
      "style": "headlineMedium",
      "color": "brandPink",
    };
    return DraggableScrollableSheet(
      controller: (cubit as OrderingCubit?)?.scrollController,
      minChildSize: 0.2,
      initialChildSize: 0.3,
      maxChildSize: 0.45,
      snap: false,
      builder: (BuildContext context, ScrollController scrollController) {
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
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                Container(
                  color: Colors.yellow,
                  height: 600,
                  width: double.infinity,
                  child: MiText.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    text: "Order Summary",
                    style: "headlineMedium",
                    color: "brandPink",
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
