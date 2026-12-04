import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/features/cart/ui/OptionsSheet/ManageItemsSheet.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:meye/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';
import 'package:meye/src/theme/theme.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ProductMessageCard extends ChatMessageCard {
  final ParamDeprecated<bool, bool>? showMerchDetails;
  final ParamDeprecated<bool, bool>? showCartButton;

  const ProductMessageCard({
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
    required super.active,
    required super.action,
    required this.showMerchDetails,
    required this.showCartButton,
  });

  @override
  EdgeInsets? get cardPadding {
    return const EdgeInsets.all(0);
  }

  double getImageWidth(BoxConstraints constraints) {
    return constraints.maxWidth * 0.5;
  }

  double getImageHeight(BoxConstraints constraints) {
    return constraints.maxWidth * 0.6;
  }

  double getCardHeight(BoxConstraints constraints, Map product) {
    if (product['ITEM_PHOTO_PATH'] == null) {
      return constraints.maxWidth * 0.5;
    }
    return constraints.maxWidth * 0.6;
  }

  bool _shouldShowListingPrice(dynamic listingPrice, dynamic price) {
    if (listingPrice == null) return false;
    final listing = num.tryParse('$listingPrice');
    final sale = num.tryParse('$price');
    if (listing == null || sale == null) return false;
    return listing != sale;
  }

  Widget _buildProductPrice(Map product) {
    final price = product['ITEM_PRICE'];
    final listingPrice = product['ITEM_LISTING_PRICE'];
    final showListing = _shouldShowListingPrice(listingPrice, price);

    if (!showListing) {
      return Row(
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
            text: '$price',
            size: 14,
            color: 't1',
            weight: 400,
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Text(
            '₹',
            style: TextStyle(
              fontSize: 12,
              color: resolveColor('t4'),
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ),
        const SizedBox(width: 3),
        MiText.internal(
          cubit: cubit,
          widgetArgs: widgetArgs,
          text: '$listingPrice',
          size: 14,
          color: 't4',
          weight: 400,
          textDecoration: 'lineThrough',
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: resolveColor('tertiary'),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '₹',
                style: TextStyle(
                  fontSize: 12,
                  color: resolveColor('onSurface'),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
              MiText.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                text: '$price',
                size: 14,
                color: 'onSurface',
                weight: 600,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget? buildCardBody(BuildContext context) {
    var product = data;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          child: Column(
            children: [
              product['MERCH_NAME'] != null &&
                      resolveParam(showMerchDetails) == true
                  ? Padding(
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
                    )
                  : const SizedBox.shrink(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 0, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '${product['ITEM_NAME']}',
                            maxLines: 3,
                            softWrap: true,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.2,
                              color: resolveColor('t1'),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              _buildProductPrice(product),
                              product["TAG_NAME"] == null
                                  ? const SizedBox.shrink()
                                  : Container(
                                      decoration: BoxDecoration(
                                        color: HexColor(product["TAG_COLOUR"]),
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      child: MiText.internal(
                                        cubit: cubit,
                                        widgetArgs: widgetArgs,
                                        text: product['TAG_NAME'],
                                        color: 't2',
                                        size: 11,
                                        weight: 600,
                                      ),
                                    ),
                            ],
                          ),
                          if (product['COMBO_ITEMS'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: SizedBox(
                                child: MiText.internal(
                                  cubit: cubit,
                                  widgetArgs: widgetArgs,
                                  text: (product['COMBO_ITEMS'] as List? ?? [])
                                      .map(
                                        (item) =>
                                            "${item['COMBO_ITEM_NAME']} x${item['COMBO_QTY']}",
                                      )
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
                                      size: 13,
                                      collapsible: true,
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: getImageWidth(constraints),
                    height: getCardHeight(constraints, product),
                    child: Stack(
                      alignment:
                          (product['ITEM_PHOTO_PATH'] as List? ?? []).isEmpty
                          ? Alignment.bottomRight
                          : Alignment.bottomCenter,
                      children: [
                        buildImage(context, constraints, product),
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: 12,
                            right:
                                (product['ITEM_PHOTO_PATH'] as List? ?? [])
                                    .isEmpty
                                ? 12
                                : 0,
                          ),
                          child: buildButtons(context, product),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildImage(
    BuildContext context,
    BoxConstraints constraints,
    var product,
  ) {
    if (product['ITEM_PHOTO_PATH'] == null ||
        (product['ITEM_PHOTO_PATH'] as List).isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: resolveColor('t3'),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      height: getImageHeight(constraints),
      width: getImageWidth(constraints),
      child: MiNetworkImage.internal(
        cubit: cubit,
        widgetArgs: widgetArgs,
        imageUrl: (product['ITEM_PHOTO_PATH'] as List?)?[0],
      ),
    );
  }

  int getQuantity(var product) {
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
    if (product['HAS_OPTIONS'] == true) {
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
    if (productCartMap.isEmpty) return [];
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
    if (productIdKey == null) return [];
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
      cubit?.invokeAction(
        action: {
          "actionType": "cartAction",
          "actionName": "showOptions",
          "product": product,
        },
        widgetArgs: widgetArgs,
      );
      return;
    }
    cubit?.invokeAction(
      action: {
        "actionType": "cartAction",
        "actionName": "increment",
        "product": product,
      },
      widgetArgs: widgetArgs,
    );
  }

  void onDecrementTap(Map product) {
    if (product['HAS_OPTIONS'] == true) {
      List<Map> entries = getOptionsEntries(product);
      if (entries.length <= 1) {
        cubit?.invokeAction(
          action: {
            "actionType": "cartAction",
            "actionName": "decrement",
            "product": product,
            if (entries.isNotEmpty)
              "cartLineKey": CartLineKeyUtil.fromCartEntry(entries.first),
          },
          widgetArgs: widgetArgs,
        );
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
    cubit?.invokeAction(
      action: {
        "actionType": "cartAction",
        "actionName": "decrement",
        "product": product,
      },
      widgetArgs: widgetArgs,
    );
  }

  Widget buildButtons(BuildContext context, var product) {
    if (cubit?.getData(key: "\${cart.enabled}", widgetArgs: {}) != true ||
        resolveParam(showCartButton) == false) {
      return const SizedBox.shrink();
    }
    int quantity = getQuantity(product);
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
          border: Border.all(
            color: resolveColor("accent") ?? CustomTheme.accent,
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
        height: 32,
        width: 100,
        decoration: BoxDecoration(
          color: resolveColor('white'),
          borderRadius: BorderRadius.circular(8),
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
        border: Border.all(color: resolveColor("accent") ?? CustomTheme.accent),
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
