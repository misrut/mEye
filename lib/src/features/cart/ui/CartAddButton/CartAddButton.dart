import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:meye/src/features/cart/ui/OptionsSheet/ManageItemsSheet.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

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
  }) : productData = ParamDeprecated(productData),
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
    Map productCartMap =
        cubit?.getData(key: "\${cart.productCartMap}", widgetArgs: {}) ?? {};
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
    if (product['HAS_OPTIONS'] == true ||
        product['HAS_BATCHES'] == true) {
      List<Map> entries = CartLineKeyUtil.entriesForItem(
        productCartMap: productCartMap,
        itemId: productId,
        productIdKey: productIdKey!,
      );
      return entries.fold<int>(
        0,
        (sum, entry) =>
            sum + (int.tryParse('${entry[productQuantityKey] ?? 0}') ?? 0),
      );
    }
    if (productCartMap[productId] == null) {
      return 0;
    }
    int quantity = productCartMap[productId][productQuantityKey];
    return quantity;
  }

  List<Map> getOptionsEntries(Map product) {
    Map productCartMap =
        cubit?.getData(key: "\${cart.productCartMap}", widgetArgs: {}) ?? {};
    if (productCartMap.isEmpty) {
      return [];
    }
    String? productIdKey = cubit?.getData(
      key: "\${cart.productIdKey}",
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
    if (productIdKey == null) {
      return [];
    }
    dynamic productId = product[productIdKey];
    return CartLineKeyUtil.entriesForItem(
      productCartMap: productCartMap,
      itemId: productId,
      productIdKey: productIdKey,
    );
  }

  void onIncrementTap(Map product) {
    // Sold-out items stay listed but cannot be added (the server also rejects them).
    if (product['SOLD_OUT'] == true) {
      return;
    }
    if (product['HAS_OPTIONS'] == true) {
      Map showOptionsAction = {
        "actionType": "cartAction",
        "actionName": "showOptions",
        "product": product,
      };
      cubit?.invokeAction(action: showOptionsAction, widgetArgs: widgetArgs);
      return;
    }
    if (product['HAS_BATCHES'] == true) {
      Map showBatchAction = {
        "actionType": "cartAction",
        "actionName": "showBatchSelection",
        "product": product,
      };
      cubit?.invokeAction(action: showBatchAction, widgetArgs: widgetArgs);
      return;
    }
    Map incrementAction = {
      "actionType": "cartAction",
      "actionName": "increment",
      "product": product,
    };
    cubit?.invokeAction(action: incrementAction, widgetArgs: widgetArgs);
  }

  void onDecrementTap(Map product) {
    if (product['HAS_OPTIONS'] == true ||
        product['HAS_BATCHES'] == true) {
      List<Map> entries = getOptionsEntries(product);
      if (entries.length <= 1) {
        String? cartLineKey = entries.isEmpty
            ? null
            : CartLineKeyUtil.fromCartEntry(entries.first);
        Map decrementAction = {
          "actionType": "cartAction",
          "actionName": "decrement",
          "product": product,
          "cartLineKey":? cartLineKey,
        };
        cubit?.invokeAction(action: decrementAction, widgetArgs: widgetArgs);
        return;
      }
      WoltModalSheet.show(
        context: cubit!.context,
        pageListBuilder: (context) => [
          WoltModalSheetPage(
            hasTopBarLayer: false,
            child: ManageItemsSheet(
              existingConfigs: entries,
              onIncrement: (config) {
                cubit?.invokeAction(
                  action: {
                    "actionType": "cartAction",
                    "actionName": "increment",
                    "product": config,
                    "cartLineKey": CartLineKeyUtil.fromCartEntry(config),
                  },
                  widgetArgs: widgetArgs,
                );
              },
              onDecrement: (config) {
                cubit?.invokeAction(
                  action: {
                    "actionType": "cartAction",
                    "actionName": "decrement",
                    "product": config,
                    "cartLineKey": CartLineKeyUtil.fromCartEntry(config),
                  },
                  widgetArgs: widgetArgs,
                );
              },
            ),
          ),
        ],
      );
      return;
    }
    Map decrementAction = {
      "actionType": "cartAction",
      "actionName": "decrement",
      "product": product,
    };
    cubit?.invokeAction(action: decrementAction, widgetArgs: widgetArgs);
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
    if (product['ITEM_REDIRECT'] == "Active") {
      return Container(
        height: 38,
        width: 128,
        decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: resolveColor("primary") ?? Colors.black),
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
          border: Border.all(color: resolveColor("primary") ?? Colors.black),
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
                'Unavailable',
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
    final bool soldOut = product['SOLD_OUT'] == true;
    if (soldOut && quantity <= 0) {
      return Container(
        height: 38,
        width: 128,
        decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(Icons.remove_shopping_cart_outlined, size: 18, color: Colors.grey),
            const SizedBox(width: 4),
            const Text(
              'Sold out',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const Spacer(),
          ],
        ),
      );
    }
    return Container(
      height: 38,
      width: 128,
      decoration: BoxDecoration(
        color: resolveColor('white'),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: resolveColor("primary") ?? Colors.black),
      ),
      child: quantity <= 0
          ? InkWell(
              onTap: () {
                onIncrementTap(product);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Icon(Icons.add, size: 22, color: resolveColor('green')),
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
                          onDecrementTap(product);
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
                (!active || soldOut)
                    ? const SizedBox.shrink()
                    : InkWell(
                        onTap: () {
                          onIncrementTap(product);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.add,
                            size: 24,
                            color: resolveColor('green'),
                          ),
                        ),
                      ),
              ],
            ),
    );
  }
}
