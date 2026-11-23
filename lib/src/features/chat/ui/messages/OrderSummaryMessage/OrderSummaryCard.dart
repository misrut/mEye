import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/uiShared/MiLoadingPage.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:meye/src/features/chat/helpers/ChatMessageCardHelper.dart';

class OrderSummaryCardBody extends MiStatefulWidget {
  final Param<dynamic, dynamic> data = const Param('data');
  final Param<bool, bool> active = const Param('active');

  const OrderSummaryCardBody({super.key, required super.componentConfig});

  const OrderSummaryCardBody.builder(
    ComponentConfig componentConfig, {
    super.key,
  }) : super(componentConfig: componentConfig);

  static const String componentName = 'orderSummaryCardBody';
  @override
  String get getComponentName => componentName;

  @override
  State<OrderSummaryCardBody> createState() => _OrderSummaryCardBodyState();
}

class _OrderSummaryCardBodyState extends MiWidgetState<OrderSummaryCardBody> {
  bool editable = false;
  bool saving = false;
  bool showFullDetails = false;

  bool get active => resolveParam(widget.active) ?? false;

  EdgeInsets? get cardPadding {
    return const EdgeInsets.all(8);
  }

  @override
  void initState() {
    super.initState();
    if (widget.cubit?.getData(key: "\${cart}", widgetArgs: {}) == null ||
        !(resolveParam(widget.active) != false)) {
      editable = false;
    } else {
      editable =
          widget.cubit?.getData(key: "\${cart.editable}", widgetArgs: {}) ??
          false;
    }
  }

  void updateEditable() {
    if (widget.cubit?.getData(key: "\${cart}", widgetArgs: {}) == null ||
        !active) {
      editable = false;
    } else {
      editable =
          widget.cubit?.getData(key: "\${cart.editable}", widgetArgs: {}) ??
          false;
    }
  }

  void switchShowFullDetails() {
    setState(() {
      showFullDetails = !showFullDetails;
    });
  }

  bool _shouldShowListingPrice(dynamic listingPrice, dynamic price) {
    if (listingPrice == null) return false;
    final listing = num.tryParse('$listingPrice');
    final sale = num.tryParse('$price');
    if (listing == null || sale == null) return false;
    return listing != sale;
  }

  Map? get _summary => resolveParam(widget.data) as Map?;

  List _cartItems() {
    final itemsKey =
        widget.cubit?.getData(
          key: "\${cart.cartItemsBaseDataKey}",
          widgetArgs: {},
        ) ??
        'ITEMS';
    final items =
        widget.cubit?.getData(
          key: "\${cart.baseData.$itemsKey}",
          widgetArgs: {},
        ) ??
        [];
    return items.whereType<Map>().map((item) => Map.from(item)).toList();
  }

  /// Review response stores line items under [PRODUCTS]; [ITEMS] is null.
  List _displayProducts() {
    if (editable) {
      return _cartItems()
          .map((line) => _withSummaryDetails(line))
          .toList();
    }
    final products = _summary?['PRODUCTS'];
    if (products is List && products.isNotEmpty) {
      return products.whereType<Map>().map((item) => Map.from(item)).toList();
    }
    return _cartItems();
  }

  Map? _matchingSummaryRow(Map cartLine) {
    final products = _summary?['PRODUCTS'];
    if (products is! List) return null;

    final detailsId = cartLine['CUST_ORDER_DETAILS_ID'];
    if (detailsId != null) {
      for (final row in products.whereType<Map>()) {
        if (row['CUST_ORDER_DETAILS_ID'] == detailsId) return row;
      }
    }

    final itemId = cartLine['CUST_ORDER_DETAIL_ITEM_ID'];
    final signature = _optionIdsSignature(cartLine);
    for (final row in products.whereType<Map>()) {
      if (row['CUST_ORDER_DETAIL_ITEM_ID'] != itemId) continue;
      if (_optionIdsSignature(row) == signature) return row;
    }
    return null;
  }

  Map _withSummaryDetails(Map cartLine) {
    final summaryRow = _matchingSummaryRow(cartLine);
    if (summaryRow == null) return cartLine;

    final merged = Map.from(cartLine);
    if (summaryRow['COMBO_ITEMS'] != null) {
      merged['COMBO_ITEMS'] = summaryRow['COMBO_ITEMS'];
    }
    if (summaryRow['CUST_ORDER_DETAIL_ITEM_LISTING_PRICE'] != null) {
      merged['CUST_ORDER_DETAIL_ITEM_LISTING_PRICE'] =
          summaryRow['CUST_ORDER_DETAIL_ITEM_LISTING_PRICE'];
    }
    return merged;
  }

  List<Map> _selections(Map product) {
    final selectedOptions = product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'];
    if (selectedOptions is! Map) return [];
    return (selectedOptions['SELECTIONS'] as List?)?.whereType<Map>().toList() ??
        [];
  }

  String _optionIdsSignature(Map product) {
    final ids = _selections(product)
        .map((selection) => '${selection['OPTION_ID']}')
        .toList()
      ..sort();
    return ids.join('_');
  }

  Map _cartLineForEdit(Map displayLine) {
    final cartLines = _cartItems();
    if (cartLines.isEmpty) return displayLine;

    final itemId = displayLine['CUST_ORDER_DETAIL_ITEM_ID'];
    final signature = _optionIdsSignature(displayLine);
    for (final line in cartLines) {
      if (line['CUST_ORDER_DETAIL_ITEM_ID'] != itemId) continue;
      if (_optionIdsSignature(line) == signature) return line;
    }
    return displayLine;
  }

  Widget _buildLineItemPrice(Map product) {
    final price = product['CUST_ORDER_DETAIL_ITEM_PRICE'];
    final listingPrice = product['CUST_ORDER_DETAIL_ITEM_LISTING_PRICE'];
    final showListing = _shouldShowListingPrice(listingPrice, price);

    if (!showListing) {
      return MiText.internal(
        cubit: widget.cubit!,
        widgetArgs: widget.widgetArgs,
        text: '₹ $price',
        style: 'bodyMedium',
        color: 't1',
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MiText.internal(
          cubit: widget.cubit!,
          widgetArgs: widget.widgetArgs,
          text: '₹ $listingPrice',
          style: 'bodyMedium',
          color: 't4',
          textDecoration: 'lineThrough',
        ),
        const SizedBox(width: 4),
        MiText.internal(
          cubit: widget.cubit!,
          widgetArgs: widget.widgetArgs,
          text: '₹ $price',
          style: 'bodyMedium',
          color: 't1',
        ),
      ],
    );
  }

  Widget _buildComboItems(Map product) {
    final comboItems =
        (product['COMBO_ITEMS'] as List?)?.whereType<Map>().toList() ?? [];
    if (comboItems.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: comboItems.map((item) {
        final name = '${item['COMBO_ITEM_NAME'] ?? ''}'.trim();
        if (name.isEmpty) return const SizedBox.shrink();
        final qty = item['COMBO_QTY'];
        final qtySuffix = qty == null ? '' : ' x$qty';
        return Padding(
          padding: const EdgeInsets.only(top: 1),
          child: MiText.internal(
            cubit: widget.cubit!,
            widgetArgs: widget.widgetArgs,
            text: '$name$qtySuffix',
            style: 'bodyMedium',
            color: 't4',
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSelectedOptions(Map product) {
    final selections = _selections(product);
    if (selections.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: selections.map((selection) {
        final groupName = '${selection['GROUP_NAME'] ?? 'Option'}';
        final optionName = '${selection['OPTION_NAME'] ?? ''}'.trim();
        if (optionName.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 1),
          child: MiText.internal(
            cubit: widget.cubit!,
            widgetArgs: widget.widgetArgs,
            text: '$groupName: $optionName',
            style: 'bodyMedium',
            color: 't4',
          ),
        );
      }).toList(),
    );
  }

  String? _resolveCartLineKey(Map product) {
    final existing = product[CartLineKeyUtil.cartLineKeyField];
    if (existing != null && '$existing'.isNotEmpty) {
      return '$existing';
    }
    final optionIds = _selections(product)
        .map((selection) => selection['OPTION_ID'])
        .where((id) => id != null)
        .toList();
    if (optionIds.isEmpty) return null;
    final itemId = product['CUST_ORDER_DETAIL_ITEM_ID'];
    if (itemId == null) return null;
    return CartLineKeyUtil.build(itemId: itemId, optionIds: optionIds);
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return Container(
      padding: cardPadding,
      alignment: ChatMessageCardHelper.cardAlignment,
      constraints: const BoxConstraints(maxWidth: 412),
      decoration: BoxDecoration(
        color: resolveColor(ChatMessageCardHelper.cardColor(active)),
        borderRadius: BorderRadius.circular(16),
        border: ChatMessageCardHelper.cardBorder(
          active: active,
          hasBorder: ChatMessageCardHelper.hasBorder,
          cubit: widget.cubit!,
        ),
        boxShadow: ChatMessageCardHelper.cardShadow,
      ),
      child: buildCardBody(context),
    );
  }

  Widget? buildCardBody(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 6, top: 6),
                  child: MiText.internal(
                    cubit: widget.cubit!,
                    widgetArgs: widget.widgetArgs,
                    text: 'Order Summary',
                    style: 'titleMedium',
                    casing: 'uppercase',
                    color: 'secondary',
                  ),
                ),
                const Spacer(),
                active && !saving ? buildSaveButton() : const SizedBox.shrink(),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  buildItems(constraints: constraints, editCart: editable),
                  const SizedBox(height: 4),
                  buildAdditionalDetails(
                    constraints: constraints,
                    editable: editable,
                    showFullDetails: showFullDetails,
                    switchShowFullDetails: switchShowFullDetails,
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildSaveButton() {
    return GestureDetector(
      onTap: () async {
        if (editable) {
          Map saveCartAction = {
            "actionType": "cartAction",
            "actionName": "saveCart",
          };
          setState(() {
            saving = true;
          });
          await widget.cubit?.invokeAction(
            action: saveCartAction,
            widgetArgs: widget.widgetArgs,
          );
          setState(() {
            saving = false;
          });
        } else {
          Map editCartAction = {
            "actionType": "cartAction",
            "actionName": "editCart",
          };
          await widget.cubit?.invokeAction(
            action: editCartAction,
            widgetArgs: widget.widgetArgs,
          );
        }
        updateEditable();
        setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: resolveColor('tertiary'),
        ),
        child: MiText.internal(
          cubit: widget.cubit!,
          widgetArgs: widget.widgetArgs,
          text: editable
              ? 'Save'
              : saving
              ? 'Saving'
              : 'Edit',
          style: 'bodySmall',
          color: 'tertiary40',
        ),
      ),
    );
  }

  Widget buildItems({
    required BoxConstraints constraints,
    required bool editCart,
  }) {
    List products = _displayProducts();
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50),
          child: MiText.internal(
            cubit: widget.cubit!,
            widgetArgs: widget.widgetArgs,
            text: 'Your cart is empty!',
            style: 'bodyMedium',
            color: 't1',
          ),
        ),
      );
    }
    return Column(
      children: [
        for (var product in products)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Builder(
              builder: (context) {
                final cartLine = editCart ? product : _cartLineForEdit(product);
                Future<void> changeQty(String actionName) async {
                  final cartLineKey = _resolveCartLineKey(cartLine);
                  await widget.cubit?.invokeAction(
                    action: {
                      "actionType": "cartAction",
                      "actionName": actionName,
                      "product": cartLine,
                      if (cartLineKey != null) "cartLineKey": cartLineKey,
                    },
                    widgetArgs: widget.widgetArgs,
                  );
                  if (mounted) setState(() {});
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MiText.internal(
                            cubit: widget.cubit!,
                            widgetArgs: widget.widgetArgs,
                            text: '${product['CUST_ORDER_DETAIL_ITEM_NAME']}',
                            style: 'bodyLarge',
                            color: 't1',
                          ),
                          _buildComboItems(product),
                          _buildSelectedOptions(product),
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: _buildLineItemPrice(product),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (editCart &&
                        (product['CUST_ORDER_DETAIL_QTY'] ?? 0) > 0 &&
                        !saving)
                      SizedBox(
                        height: 22,
                        width: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: resolveColor('red'),
                          ),
                          child: InkWell(
                            onTap: () => changeQty('decrement'),
                            child: Container(
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.remove,
                                size: 17,
                                color: resolveColor('t2'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: editCart ? 6 : 0,
                      ),
                      child: MiText.internal(
                        cubit: widget.cubit!,
                        widgetArgs: widget.widgetArgs,
                        text: 'x${product['CUST_ORDER_DETAIL_QTY']}',
                        style: 'bodyMedium',
                        color: 'tertiary',
                      ),
                    ),
                    if (editCart && !saving)
                      SizedBox(
                        height: 22,
                        width: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: resolveColor('accent'),
                          ),
                          child: InkWell(
                            onTap: () => changeQty('increment'),
                            child: Container(
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.add,
                                size: 17,
                                color: resolveColor('t2'),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  Widget buildAdditionalDetails({
    required BoxConstraints constraints,
    required bool editable,
    required bool showFullDetails,
    required void Function() switchShowFullDetails,
  }) {
    Map<dynamic, dynamic>? cartSummary = resolveParam(widget.data) as Map?;
    if (cartSummary == null) {
      return const SizedBox.shrink();
    }
    return InkWell(
      onTap: switchShowFullDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DottedLine(
            direction: Axis.horizontal,
            dashLength: 6,
            dashGapLength: 4,
            lineThickness: 1,
          ),
          if (saving)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  children: [
                    const MiLoadingSmallNew(size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Calculating, please wait...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: resolveColor('t1'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (!editable)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    children: [
                      MiText.internal(
                        cubit: widget.cubit!,
                        widgetArgs: widget.widgetArgs,
                        text: 'Subtotal',
                        style: 'bodyMedium',
                        color: 't1',
                      ),
                      const Spacer(),
                      MiText.internal(
                        cubit: widget.cubit!,
                        widgetArgs: widget.widgetArgs,
                        text: '₹ ${cartSummary['SUBTOTAL']}',
                        style: 'bodyMedium',
                        color: 't1',
                      ),
                    ],
                  ),
                ),
                showFullDetails
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MiText.internal(
                            cubit: widget.cubit!,
                            widgetArgs: widget.widgetArgs,
                            text: 'Discounts',
                            style: 'bodyMedium',
                            color: 't1',
                          ),
                          for (Map discount in cartSummary['DISCOUNTS'] ?? [])
                            if (discount['DISCOUNT_AMOUNT'] != null &&
                                discount['DISCOUNT_AMOUNT'] != 0)
                              Row(
                                children: [
                                  (discount['CUST_ORDER_DETAIL_ITEM_ID'] !=
                                          null)
                                      ? SizedBox(
                                          width: 200,
                                          child: Text(
                                            ' (${discount['CUST_ORDER_DETAIL_ITEM_NAME']})',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                              color: resolveColor('t4'),
                                            ),
                                          ),
                                        )
                                      : SizedBox(
                                          width: 200,
                                          child: MiText.internal(
                                            cubit: widget.cubit!,
                                            widgetArgs: widget.widgetArgs,
                                            text: ' Other Discounts',
                                            style: 'bodyMedium',
                                            color: 't4',
                                          ),
                                        ),
                                  const Spacer(),
                                  MiText.internal(
                                    cubit: widget.cubit!,
                                    widgetArgs: widget.widgetArgs,
                                    text: '- ₹ ${discount['DISCOUNT_AMOUNT']}',
                                    style: 'bodyMedium',
                                    color: 't4',
                                  ),
                                ],
                              ),
                          Row(
                            children: [
                              MiText.internal(
                                cubit: widget.cubit!,
                                widgetArgs: widget.widgetArgs,
                                text: 'Total Discount',
                                style: 'bodyMedium',
                                color: 't1',
                              ),
                              const Spacer(),
                              Text(
                                '- ₹ ${cartSummary['DISCOUNT_TOTAL']}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: resolveColor('t1'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                      )
                    : Row(
                        children: [
                          MiText.internal(
                            cubit: widget.cubit!,
                            widgetArgs: widget.widgetArgs,
                            text: 'Additional Discount',
                            style: 'bodyMedium',
                            color: 't4',
                          ),
                          const Spacer(),
                          MiText.internal(
                            cubit: widget.cubit!,
                            widgetArgs: widget.widgetArgs,
                            text: '- ₹ ${cartSummary['DISCOUNT_TOTAL']}',
                            style: 'bodyMedium',
                            color: 't4',
                          ),
                        ],
                      ),
                if ((cartSummary['LOYALTY_DISCOUNT_AMOUNT'] ?? 0) != 0)
                  Row(
                    children: [
                      MiText.internal(
                        cubit: widget.cubit!,
                        widgetArgs: widget.widgetArgs,
                        text: 'Loyalty Points',
                        style: 'bodyMedium',
                        color: showFullDetails ? 't1' : 't4',
                      ),
                      const Spacer(),
                      Text(
                        '- ₹ ${cartSummary['LOYALTY_DISCOUNT_AMOUNT']}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: resolveColor(showFullDetails ? 't1' : 't4'),
                        ),
                      ),
                    ],
                  ),
                showFullDetails
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MiText.internal(
                            cubit: widget.cubit!,
                            widgetArgs: widget.widgetArgs,
                            text: 'Charges',
                            style: 'bodyMedium',
                            color: 't1',
                          ),
                          for (Map charge in cartSummary['CHARGES'] ?? [])
                            Row(
                              children: [
                                MiText.internal(
                                  cubit: widget.cubit!,
                                  widgetArgs: widget.widgetArgs,
                                  text: '${charge['CHARGE_GROUP']}',
                                  style: 'bodyMedium',
                                  color: 't4',
                                ),
                                if (charge['CUST_ORDER_DETAIL_ITEM_ID'] != null)
                                  SizedBox(
                                    width: 100,
                                    child: MiText.internal(
                                      cubit: widget.cubit!,
                                      widgetArgs: widget.widgetArgs,
                                      text:
                                          ' (${charge['CUST_ORDER_DETAIL_ITEM_NAME']})',
                                      style: 'bodyMedium',
                                      color: 't4',
                                    ),
                                  ),
                                const Spacer(),
                                MiText.internal(
                                  cubit: widget.cubit!,
                                  widgetArgs: widget.widgetArgs,
                                  text: '₹ ${charge['ITEM_CHARGE']}',
                                  style: 'bodyMedium',
                                  color: 't4',
                                ),
                              ],
                            ),
                          if (cartSummary['CHARGE_TOTAL'] != null &&
                              cartSummary['CHARGE_TOTAL'] != 0)
                            Row(
                              children: [
                                MiText.internal(
                                  cubit: widget.cubit!,
                                  widgetArgs: widget.widgetArgs,
                                  text: 'Total Charges',
                                  style: 'bodyMedium',
                                  color: 't1',
                                ),
                                const Spacer(),
                                Text(
                                  '₹ ${cartSummary['CHARGE_TOTAL']}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: resolveColor('t1'),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 4),
                        ],
                      )
                    : Row(
                        children: [
                          MiText.internal(
                            cubit: widget.cubit!,
                            widgetArgs: widget.widgetArgs,
                            text: 'Additional Charges',
                            style: 'bodyMedium',
                            color: 't4',
                          ),
                          const Spacer(),
                          MiText.internal(
                            cubit: widget.cubit!,
                            widgetArgs: widget.widgetArgs,
                            text: '₹ ${cartSummary['CHARGE_TOTAL']}',
                            style: 'bodyMedium',
                            color: 't4',
                          ),
                        ],
                      ),
                MiText.internal(
                  cubit: widget.cubit!,
                  widgetArgs: widget.widgetArgs,
                  text: !showFullDetails ? 'View Details' : 'Hide Details',
                  style: 'bodySmall',
                  color: 'tertiary',
                ),
                const SizedBox(height: 8),
                Divider(color: resolveColor('t1'), height: 2, thickness: 1),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 0),
                  child: Row(
                    children: [
                      MiText.internal(
                        cubit: widget.cubit!,
                        widgetArgs: widget.widgetArgs,
                        text: 'Total',
                        style: 'titleSmall',
                        casing: 'uppercase',
                        color: 't1',
                      ),
                      const Spacer(),
                      Text(
                        '₹ ${cartSummary['TOTAL']}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: resolveColor('t1'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
