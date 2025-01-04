import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/uiShared/MiLoadingPage.dart';
import 'package:misrut_core/src/features/chat/helpers/ChatMessageCardHelper.dart';

class OrderSummaryCardBody extends MiStatefulWidget {
  final Param<dynamic, dynamic> data = const Param('data');
  final Param<bool, bool> active = const Param('active');

  const OrderSummaryCardBody({
    super.key,
    required super.componentConfig,
  });

  const OrderSummaryCardBody.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'orderSummaryCardBody';
  @override
  String get getComponentName => componentName;

  @override
  State<OrderSummaryCardBody> createState() => _OrderSummaryCardBodyState();
}

class _OrderSummaryCardBodyState extends MiState<OrderSummaryCardBody> {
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
      editable = widget.cubit?.getData(
            key: "\${cart.editable}",
            widgetArgs: {},
          ) ??
          false;
    }
  }

  void updateEditable() {
    if (widget.cubit?.getData(key: "\${cart}", widgetArgs: {}) == null ||
        !active) {
      editable = false;
    } else {
      editable = widget.cubit?.getData(
            key: "\${cart.editable}",
            widgetArgs: {},
          ) ??
          false;
    }
  }

  void switchShowFullDetails() {
    setState(() {
      showFullDetails = !showFullDetails;
    });
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return Container(
      padding: cardPadding,
      alignment: ChatMessageCardHelper.cardAlignment,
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
                  child: Text(
                    'Order Summary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: resolveColor('t1'),
                    ),
                  ),
                ),
                const Spacer(),
                active && !saving
                    ? buildSaveButton()
                    : const SizedBox.shrink(),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
            "actionName": "saveCart"
          };
          setState(() {
            saving = true;
          });
          await widget.cubit?.invokeAction(
              action: saveCartAction, widgetArgs: widget.widgetArgs);
          setState(() {
            saving = false;
          });
        } else {
          Map editCartAction = {
            "actionType": "cartAction",
            "actionName": "editCart"
          };
          await widget.cubit?.invokeAction(
              action: editCartAction, widgetArgs: widget.widgetArgs);
        }
        updateEditable();
        setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: resolveColor('lightAccent'),
        ),
        child: Text(
          editable
              ? 'Save'
              : saving
                  ? 'Saving'
                  : 'Edit',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: resolveColor('darkAccent'),
          ),
        ),
      ),
    );
  }

  Widget buildItems({
    required BoxConstraints constraints,
    required bool editCart,
  }) {
    String? cartItemsBaseDataKey = widget.cubit?.getData(
      key: "\${cart.cartItemsBaseDataKey}",
      widgetArgs: {},
    );
    List products = widget.cubit?.getData(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          widgetArgs: {},
        ) ??
        [];
    if (products.isEmpty) {
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50),
          child: Text(
            'Your cart is empty!',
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${product['CUST_ORDER_DETAIL_ITEM_NAME']}',
                        style: TextStyle(
                          fontSize: 16,
                          color: resolveColor('t1'),
                          fontWeight: FontWeight.w400,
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
                const SizedBox(width: 8),
                editCart &&
                        (product['CUST_ORDER_DETAIL_QTY'] ?? 0) > 0 &&
                        !saving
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
                              widget.cubit?.invokeAction(
                                  action: decrementAction,
                                  widgetArgs: widget.widgetArgs);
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
                editCart == true && !saving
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
                              widget.cubit?.invokeAction(
                                  action: incrementAction,
                                  widgetArgs: widget.widgetArgs);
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
                Text(
                  '₹ ${product['CUST_ORDER_DETAIL_ITEM_PRICE']}',
                  style: TextStyle(
                    fontSize: 16,
                    color: resolveColor('t1'),
                    fontWeight: FontWeight.w400,
                  ),
                ),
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
                      Text(
                        'Subtotal',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: resolveColor('t1'),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '₹ ${cartSummary['SUBTOTAL']}',
                        style: TextStyle(
                          fontSize: 15,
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
                                  Text(
                                    '- ₹ ${discount['DISCOUNT_AMOUNT']}',
                                    style: TextStyle(
                                      fontSize: 15,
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
                          Text(
                            'Additional Discount',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: resolveColor('t4'),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '- ₹ ${cartSummary['DISCOUNT_TOTAL']}',
                            style: TextStyle(
                              fontSize: 15,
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
                                if (charge['CUST_ORDER_DETAIL_ITEM_ID'] != null)
                                  SizedBox(
                                    width: 100,
                                    child: Text(
                                      ' (${charge['CUST_ORDER_DETAIL_ITEM_NAME']})',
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
                                Text(
                                  '₹ ${charge['ITEM_CHARGE']}',
                                  style: TextStyle(
                                    fontSize: 15,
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
                                Text(
                                  '₹ ${cartSummary['CHARGE_TOTAL']}',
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
                          Text(
                            'Additional Charges',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: resolveColor('t4'),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '₹ ${cartSummary['CHARGE_TOTAL']}',
                            style: TextStyle(
                              fontSize: 15,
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
                const SizedBox(height: 8),
                Divider(
                  color: resolveColor('t1'),
                  height: 2,
                  thickness: 1,
                ),
                const SizedBox(height: 6),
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
