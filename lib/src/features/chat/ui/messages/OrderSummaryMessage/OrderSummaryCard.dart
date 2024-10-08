import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

class OrderSummaryCard extends ChatMessageCard {
  const OrderSummaryCard({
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
  });

  @override
  EdgeInsets? get cardPadding {
    return const EdgeInsets.all(8);
  }

  @override
  Widget? buildCardBody(BuildContext context) {
    bool editable = false;
    bool showFullDetails = false;
    if (cubit?.getData(key: "\${cart}", widgetArgs: {}) == null || !active) {
      editable = false;
    } else {
      editable = cubit?.getData(
            key: "\${cart.editable}",
            widgetArgs: {},
          ) ??
          false;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return StatefulBuilder(
          builder: (context, setState) {
            void switchShowFullDetails() {
              setState(() {
                showFullDetails = !showFullDetails;
              });
            }
        
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: resolveColor('t1'),
                      ),
                    ),
                    const Spacer(),
                    active
                        ? GestureDetector(
                            onTap: () {
                              if (editable) {
                                Map saveCartAction = {
                                  "actionType": "cartAction",
                                  "actionName": "saveCart"
                                };
                                cubit?.invokeAction(
                                    action: saveCartAction, widgetArgs: widgetArgs);
                              } else {
                                Map editCartAction = {
                                  "actionType": "cartAction",
                                  "actionName": "editCart"
                                };
                                cubit?.invokeAction(
                                    action: editCartAction, widgetArgs: widgetArgs);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 22, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: resolveColor('lightAccent'),
                              ),
                              child: Text(
                                editable ? 'Save' : 'Edit',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: resolveColor('darkAccent'),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ],
                ),
                const SizedBox(height: 16),
                buildItems(
                  constraints: constraints,
                  editCart: editable,
                ),
                const SizedBox(height: 4),
                buildAdditionalDetails(
                  constraints: constraints,
                  editable: editable,
                  showFullDetails: showFullDetails,
                  switchShowFullDetails: switchShowFullDetails,
                ),
                const SizedBox(height: 8),
              ],
            );
          },
        );
      }
    );
  }

  Widget buildItems({
    required BoxConstraints constraints,
    required bool editCart,
  }) {
    String? cartItemsBaseDataKey = cubit?.getData(
      key: "\${cart.cartItemsBaseDataKey}",
      widgetArgs: {},
    );
    List products = cubit?.getData(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          widgetArgs: {},
        ) ??
        [];
    if (products.isEmpty) {
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50),
          child: Text(
            'No items added yet.',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: resolveColor('t1'),
            ),
          ),
        ),
      );
    }
    return Column(
      children: [
        for (var product in products)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: constraints.maxWidth * 0.9,
                        child: Wrap(
                          children: [
                            Text(
                              '${product['CUST_ORDER_DETAIL_ITEM_NAME']}',
                              style: TextStyle(
                                fontSize: 16,
                                color: resolveColor('t1'),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // const SizedBox(height: 2),
                      (product['COMBO_ITEMS'] != null &&
                              product['COMBO_ITEMS'].isNotEmpty)
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: (product['COMBO_ITEMS'] as List)
                                  .map((item) => Padding(
                                        padding: const EdgeInsets.only(top: 0),
                                        child: Text(
                                          "${item['COMBO_ITEM_NAME']} x${item['COMBO_QTY']}",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: resolveColor('t4'),
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            )
                          : const SizedBox.shrink(),
                    ],
                  ),
                ),
                // const Spacer(),
                const SizedBox(width: 6),
                editCart && (product['CUST_ORDER_DETAIL_QTY'] ?? 0) > 0
                    ? SizedBox(
                        height: 22,
                        width: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: resolveColor('red'),
                          ),
                          child: InkWell(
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
                                size: 17,
                                color: resolveColor('t2'),
                              ),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    'x${product['CUST_ORDER_DETAIL_QTY']}',
                    style: TextStyle(
                      fontSize: 16,
                      color: resolveColor('darkAccent'),
                    ),
                  ),
                ),
                editCart == true
                    ? SizedBox(
                        height: 22,
                        width: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: resolveColor('accent'),
                          ),
                          child: InkWell(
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
                                size: 17,
                                color: resolveColor('t2'),
                              ),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    '₹',
                    style: TextStyle(
                      fontSize: 11,
                      color: resolveColor('t1'),
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '${product['CUST_ORDER_DETAIL_ITEM_PRICE']}',
                  style: TextStyle(
                    fontSize: 15,
                    color: resolveColor('t1'),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(width: 6),
              ],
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
    Map<dynamic, dynamic>? cartSummary = resolveParam(data) as Map?;
    if (cartSummary == null) {
      return const SizedBox.shrink();
    }
    return InkWell(
      onTap: switchShowFullDetails,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DottedLine(
              direction: Axis.horizontal,
              dashLength: 6,
              dashGapLength: 6,
              lineThickness: 1,
            ),
            if (!editable)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Row(
                      children: [
                        Text(
                          'Subtotal',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: resolveColor('t1'),
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(top: 1, right: 4),
                          child: Text(
                            '₹',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: resolveColor('t1'),
                            ),
                          ),
                        ),
                        Text(
                          '${cartSummary['SUBTOTAL']}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: resolveColor('t1'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  showFullDetails
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discounts',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: resolveColor('t1'),
                              ),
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
                                            child: Text(
                                              ' Other Discounts',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w400,
                                                color: resolveColor('t4'),
                                              ),
                                            ),
                                          ),
                                    const Spacer(),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 1, right: 4),
                                      child: Text(
                                        '-₹',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: resolveColor('t4'),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${discount['DISCOUNT_AMOUNT']}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                        color: resolveColor('t4'),
                                      ),
                                    ),
                                  ],
                                ),
                            Row(
                              children: [
                                Text(
                                  'Total Discount',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: resolveColor('t1'),
                                  ),
                                ),
                                const Spacer(),
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 1, right: 4),
                                  child: Text(
                                    '-₹',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: resolveColor('t1'),
                                    ),
                                  ),
                                ),
                                Text(
                                  '${cartSummary['DISCOUNT_TOTAL']}',
                                  style: TextStyle(
                                    fontSize: 16,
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
                            Text(
                              'Additional Discount',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: resolveColor('t4'),
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: const EdgeInsets.only(top: 1, right: 4),
                              child: Text(
                                '-₹',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: resolveColor('t4'),
                                ),
                              ),
                            ),
                            Text(
                              '${cartSummary['DISCOUNT_TOTAL']}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: resolveColor('t4'),
                              ),
                            ),
                          ],
                        ),
                  showFullDetails
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Charges',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: resolveColor('t1'),
                              ),
                            ),
                            for (Map charge in cartSummary['CHARGES'] ?? [])
                              Row(
                                children: [
                                  Text(
                                    '${charge['CHARGE_GROUP']}',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: resolveColor('t4'),
                                    ),
                                  ),
                                  if (charge['CUST_ORDER_DETAIL_ITEM_ID'] !=
                                      null)
                                    SizedBox(
                                      width: 100,
                                      child: Text(
                                        ' (${charge['CHARGE_ITEM_NAME']})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                          color: resolveColor('t4'),
                                        ),
                                      ),
                                    ),
                                  const Spacer(),
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 1, right: 4),
                                    child: Text(
                                      '₹',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: resolveColor('t4'),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${charge['ITEM_CHARGE']}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      color: resolveColor('t4'),
                                    ),
                                  ),
                                ],
                              ),
                            if (cartSummary['CHARGE_TOTAL'] != null &&
                                cartSummary['CHARGE_TOTAL'] != 0)
                              Row(
                                children: [
                                  Text(
                                    'Total Charges',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: resolveColor('t1'),
                                    ),
                                  ),
                                  const Spacer(),
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 1, right: 4),
                                    child: Text(
                                      '₹',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: resolveColor('t1'),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${cartSummary['CHARGE_TOTAL']}',
                                    style: TextStyle(
                                      fontSize: 16,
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
                            Text(
                              'Additional Charges',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: resolveColor('t4'),
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: const EdgeInsets.only(top: 1, right: 4),
                              child: Text(
                                '₹',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: resolveColor('t4'),
                                ),
                              ),
                            ),
                            Text(
                              '${cartSummary['CHARGE_TOTAL']}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: resolveColor('t4'),
                              ),
                            ),
                          ],
                        ),
                  Text(
                    !showFullDetails ? 'View Details' : 'Hide Details',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: resolveColor('accent'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(
                    color: resolveColor('t1'),
                    height: 2,
                    thickness: 1,
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 0),
                    child: Row(
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: resolveColor('t1'),
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(top: 1, right: 4),
                          child: Text(
                            '₹',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: resolveColor('t1'),
                            ),
                          ),
                        ),
                        Text(
                          '${cartSummary['TOTAL']}',
                          style: TextStyle(
                            fontSize: 18,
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
      ),
    );
  }
}
