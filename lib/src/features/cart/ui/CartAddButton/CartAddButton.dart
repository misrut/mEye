import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class CartAddButton extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Map, Map>? productData;
  final ParamDeprecated<bool, bool>? active;

  const CartAddButton({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.productData,
    required this.active,
  });

  CartAddButton.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? productData,
    bool? active,
  })  : productData = ParamDeprecated(productData),
        active = ParamDeprecated(active),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  int getQuantity(Map product) {
    Map productCartMap = cubit?.getData(
          key: "\${cart.productCartMap}",
          widgetArgs: {},
        ) ??
        {};
    if (productCartMap.isEmpty) {
      return 0;
    }
    String? productIdKey = cubit?.getData(
      key: "\${cart.productIdKey}",
      widgetArgs: {},
    );
    String? productQuantityKey = cubit?.getData(
      key: "\${cart.productQuantityKey}",
      widgetArgs: {},
    );
    Map? productKeyMapping = cubit?.getData(
      key: "\${cart.productKeyMapping}",
      widgetArgs: {},
    );
    if (productKeyMapping != null) {
      productIdKey = productKeyMapping.entries
          .firstWhere((e) => e.value == productIdKey)
          .key;
    }
    var productId = product[productIdKey];
    if (productCartMap[productId] == null) {
      return 0;
    }
    int quantity = productCartMap[productId][productQuantityKey];
    return quantity;
  }

  @override
  Widget buildWidget(BuildContext context) {
    Map product = resolveParam(productData) ?? {};
    if (cubit?.getData(key: "\${cart.enabled}", widgetArgs: {}) != true) {
      return const SizedBox.shrink();
    }
    int quantity = getQuantity(product);
    bool active = resolveParam(this.active) ?? true;
    if (!active && quantity == 0) {
      return const SizedBox.shrink();
    }
    if (product['HAS_VARIANTS'] == 1) {
      return Container(
        height: 32,
        width: 80,
        decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: resolveColor("primary") ?? Colors.black,
          ),
        ),
        child: quantity <= 0
            ? InkWell(
                onTap: () {
                  Map action = {
                    "actionType": "showBottomSheet",
                    "bottomSheet": {
                      "component": "selectFromListBottomSheet",
                      "selectedItems": product['VARIANT_OPTIONS'],
                      "pageTitle": null,
                      "removeHeader": true,
                      "pageItemName": "Variants",
                      "height": 700,
                      "pageItemsApi": {
                        "actionType": "apiCall",
                        "path": "/gl",
                        "apiWorkflow": "item",
                        "apiAction": "getVariantByItemId",
                        "data": {
                          "ITEM_ID": product['ITEM_ID'],
                          "limit": 1.79e+308,
                          "offset": 1
                        }
                      },
                      "pageItemsId": "OPTION_ID",
                      "pageItemsQuantity": false,
                      "pageItemSearchProps": ["OPTION_NAME"],
                      "pageItemCardLine1": "\${OPTION_NAME}",
                      "pageItemCardLine2": "\${VARIANT_NAME}"
                    }
                  };
                  cubit?.invokeAction(action: action, widgetArgs: widgetArgs);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Icon(
                      Icons.add,
                      size: 22,
                      color: resolveColor('green'),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'Add',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: resolveColor('t1'),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Spacer(),
                  ],
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  quantity <= 0
                      ? const SizedBox.shrink()
                      : !active
                          ? const SizedBox.shrink()
                          : InkWell(
                              onTap: () {
                                Map decrementAction = {
                                  "actionType": "cartAction",
                                  "actionName": "decrement",
                                  "product": product,
                                };
                                cubit?.invokeAction(
                                    action: decrementAction,
                                    widgetArgs: widgetArgs);
                              },
                              child: Container(
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.remove,
                                  size: 22,
                                  color: resolveColor('red'),
                                ),
                              ),
                            ),
                  active
                      ? Container(
                          // height: 30,
                          // color: Colors.red,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            '${quantity > 0 ? quantity : ''}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: resolveColor('t1'),
                            ),
                          ),
                        )
                      : Container(
                          // height: 34,
                          // color: Colors.red,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            quantity > 0 ? 'x$quantity' : '',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: resolveColor('t1'),
                            ),
                          ),
                        ),
                  !active
                      ? const SizedBox.shrink()
                      : InkWell(
                          onTap: () {
                            Map incrementAction = {
                              "actionType": "cartAction",
                              "actionName": "increment",
                              "product": product,
                            };
                            cubit?.invokeAction(
                                action: incrementAction,
                                widgetArgs: widgetArgs);
                          },
                          child: Container(
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.add,
                              size: 22,
                              color: resolveColor('green'),
                            ),
                          ),
                        )
                ],
              ),
      );
    }
    if (product['ITEM_REDIRECT'] == "Active") {
      return Container(
        height: 38,
        width: 128,
        decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: resolveColor("primary") ?? Colors.black,
          ),
        ),
        child: InkWell(
          onTap: () {
            Map action = {
              "actionType": "openUrl",
              "url": product['ITEM_URL_LINK'],
            };
            cubit?.invokeAction(action: action, widgetArgs: widgetArgs);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Icon(
                Icons.arrow_outward_rounded,
                size: 18,
                color: resolveColor('green'),
              ),
              const SizedBox(width: 2),
              Text(
                'Open',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: resolveColor('t1'),
                ),
              ),
              const SizedBox(width: 4),
              const Spacer(),
            ],
          ),
        ),
      );
    }
    if (product['ITEM_STATUS'] == "Inactive" ||
        product['CAT_STATUS'] == "Inactive") {
      return Container(
        height: 38,
        width: 128,
        decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: resolveColor("primary") ?? Colors.black,
          ),
        ),
        child: InkWell(
          onTap: () {},
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Icon(
                Icons.remove_shopping_cart_outlined,
                size: 18,
                color: resolveColor('red'),
              ),
              const SizedBox(width: 2),
              Text(
                'Out of stock',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: resolveColor('red'),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      );
    }
    return Container(
      height: 38,
      width: 128,
      decoration: BoxDecoration(
        color: resolveColor('white'),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: resolveColor("primary") ?? Colors.black,
        ),
      ),
      child: quantity <= 0
          ? InkWell(
              onTap: () {
                Map incrementAction = {
                  "actionType": "cartAction",
                  "actionName": "increment",
                  "product": product,
                };
                cubit?.invokeAction(
                    action: incrementAction, widgetArgs: widgetArgs);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Icon(
                    Icons.add,
                    size: 22,
                    color: resolveColor('green'),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: resolveColor('t1'),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Spacer(),
                ],
              ),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                quantity <= 0
                    ? const SizedBox.shrink()
                    : !active
                        ? const SizedBox.shrink()
                        : InkWell(
                            onTap: () {
                              Map decrementAction = {
                                "actionType": "cartAction",
                                "actionName": "decrement",
                                "product": product,
                              };
                              cubit?.invokeAction(
                                  action: decrementAction,
                                  widgetArgs: widgetArgs);
                            },
                            child: Container(
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.remove,
                                size: 24,
                                color: resolveColor('red'),
                              ),
                            ),
                          ),
                const SizedBox(width: 8),
                active
                    ? Container(
                        // height: 30,
                        // color: Colors.red,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '${quantity > 0 ? quantity : ''}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: resolveColor('t1'),
                          ),
                        ),
                      )
                    : Container(
                        // height: 34,
                        // color: Colors.red,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          quantity > 0 ? 'x$quantity' : '',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: resolveColor('t1'),
                          ),
                        ),
                      ),
                const SizedBox(width: 8),
                !active
                    ? const SizedBox.shrink()
                    : InkWell(
                        onTap: () {
                          Map incrementAction = {
                            "actionType": "cartAction",
                            "actionName": "increment",
                            "product": product,
                          };
                          cubit?.invokeAction(
                              action: incrementAction, widgetArgs: widgetArgs);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.add,
                            size: 24,
                            color: resolveColor('green'),
                          ),
                        ),
                      )
              ],
            ),
    );
  }
}
