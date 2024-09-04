import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImageWithDialog.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/features/chat/ui/messages/BaseMessageList/BaseMessageCard.dart';
import 'package:misrut_core/src/theme/theme.dart';

class ProductCard extends BaseMessageCard {
  const ProductCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.data,
    required super.constraints,
    required super.active,
    required super.action,
  });

  @override
  EdgeInsets? get cardPadding {
    return const EdgeInsets.all(6);
  }

  @override
  Widget? buildCardBody(BuildContext context) {
    var product = data;
    return Column(
      children: [
        product['MERCH_NAME'] == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    data['MERCH_LOGO_PATH'] == null
                        ? const SizedBox.shrink()
                        : Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: resolveColor('white'),
                            ),
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            height: 28,
                            width: 28,
                            margin: const EdgeInsets.only(right: 8),
                            child: MiNetworkImage.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              imageUrl: data['MERCH_LOGO_PATH'],
                            ),
                          ),
                    Text(
                      product['MERCH_NAME'] ?? '',
                      style: TextStyle(
                        fontSize: 16,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
        Row(
          crossAxisAlignment:
              (product['ITEM_PHOTO_PATH'] as List? ?? []).isEmpty
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 0, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${product['ITEM_NAME']}',
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 18,
                        color: resolveColor('t1'),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    // MiText.internal(
                    //   cubit: cubit,
                    //   widgetArgs: widgetArgs,
                    //   text: '${resolvedData['ITEM_NAME']}',
                    //   size: 18,
                    //   color: 't1',
                    //   weight: 700,
                    // ),
                    const SizedBox(height: 3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Text(
                                '₹',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: resolveColor('t1'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 3),
                            MiText.internal(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              text: '${product['ITEM_PRICE']}',
                              size: 16,
                              color: 't1',
                              weight: 400,
                            ),
                          ],
                        ),
                        product["TAG_NAME"] == null
                            ? const SizedBox.shrink()
                            : Container(
                                decoration: BoxDecoration(
                                  color: HexColor(product["TAG_COLOUR"]),
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                child: MiText.internal(
                                  cubit: cubit,
                                  widgetArgs: widgetArgs,
                                  text: product['TAG_NAME'],
                                  color: 't2',
                                  size: 12,
                                  weight: 600,
                                ),
                              ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: SizedBox(
                        child: MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text: (product['COMBO_ITEMS'] as List? ?? [])
                              .map((item) =>
                                  "${item['COMBO_ITEM_NAME']} x${item['COMBO_QTY']}")
                              .join('\n'),
                          color: 't4',
                          size: 14,
                          collapsible: false,
                        ),
                      ),
                    ),
                    (product['ITEM_DESC'] == null)
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: SizedBox(
                              child: MiText.internal(
                                cubit: cubit,
                                widgetArgs: widgetArgs,
                                text: product['ITEM_DESC'],
                                color: 't4',
                                size: 14,
                                collapsible: true,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 86,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  buildImage(context, product),
                  buildButtons(context, product),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildImage(BuildContext context, var product) {
    if (product['ITEM_PHOTO_PATH'] == null ||
        (product['ITEM_PHOTO_PATH'] as List).isEmpty) {
      return const SizedBox.shrink();
    }
    bool showButton = true;
    if (cubit?.getData(key: "\${cart.enabled}", widgetArgs: {}) != true) {
      return const SizedBox.shrink();
    }
    int quantity = getQuantity(product);
    if (!active && quantity == 0) {
      showButton = false;
    }
    return Container(
      margin: EdgeInsets.only(bottom: showButton ? 12 : 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: resolveColor('t3'),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      height: 88,
      width: 88,
      child: MiNetworkImageWithDialog.internal(
        cubit: cubit,
        widgetArgs: widgetArgs,
        imageUrl: product['ITEM_PHOTO_PATH'],
      ),
    );
  }

  int getQuantity(var product) {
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

  Widget buildButtons(BuildContext context, var product) {
    if (cubit?.getData(key: "\${cart.enabled}", widgetArgs: {}) != true) {
      return const SizedBox.shrink();
    }
    int quantity = getQuantity(product);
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
              color: resolveColor("accent") ?? CustomTheme.accent,
            )),
        child: quantity <= 0
            ? InkWell(
                onTap: () {
                  Map<String, dynamic> action = {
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
                                Map<String, dynamic> decrementAction = {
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
                            Map<String, dynamic> incrementAction = {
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
        height: 32,
        width: 80,
        decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          onTap: () {
            Map<String, dynamic> action = {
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
    return Container(
      height: 32,
      width: 80,
      decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: resolveColor("accent") ?? CustomTheme.accent,
          )),
      child: quantity <= 0
          ? InkWell(
              onTap: () {
                Map<String, dynamic> incrementAction = {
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
                              Map<String, dynamic> decrementAction = {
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
                          Map<String, dynamic> incrementAction = {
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
                            size: 22,
                            color: resolveColor('green'),
                          ),
                        ),
                      )
              ],
            ),
    );
  }
}
