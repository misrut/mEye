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
    const data = [
      {
        "categoryName": "CATEGORY 1",
        "items": [
          {"name": "Item 1", "price": "900"},
          {"name": "Item 2", "price": "850"},
          {"name": "Item 3", "price": "920"}
        ]
      },
      {
        "categoryName": "CATEGORY 2",
        "items": [
          {"name": "Item 4", "price": "700"},
          {"name": "Item 5", "price": "750"}
        ]
      }
    ];

    const pageConfig = {
      "searchable": true,
      "searchFieldConfig": {
        "label": "Search for item. eg Pizza",
        "labelBehaviour": "hide",
        "props": ["ITEM_NAME", "ITEM_CODE", "ITEM_DESC"]
      },
      "itemListKey": "\${ITEMS}",
      "itemNameKey": "\${ITEM_NAME}",
      "categoryNameKey": "\${CAT_NAME}",
      "itemDescription": "\${ITEM_DESC}",
      "itemImageKey": "\${ITEM_PHOTO_PATH}",
      "selectedItemsKey": "\${SELECTED_ITEMS}",
      "orderSummaryConfig": {
        "emptyDisplayText": "No items added to the order",
        "body": {}
      },
      "completeAction": {}
    };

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
                              padding: const EdgeInsets.symmetric(horizontal: 20.0),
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
                                          "quantityKey": "\${quantityKey}",
                                          "onIncrement": "increment",
                                          "onDecrement": "decrement",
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
                    _buildOrderSummary(),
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
    return MiBottomCard.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      childComponent: const {
        "component": "text",
        "text": "Order Summary",
        "style": "headlineMedium",
        "color": "brandPink",
      },
    );
  }
}
