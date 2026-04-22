import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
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

  Map? _getSelectedOptions(Map product) {
    dynamic rawSelectedOptions = product['CUST_ORDER_DETAIL_SELECTED_OPTIONS'];
    if (rawSelectedOptions is Map) {
      return rawSelectedOptions;
    }
    if (rawSelectedOptions is String && rawSelectedOptions.isNotEmpty) {
      try {
        dynamic decoded = jsonDecode(rawSelectedOptions);
        if (decoded is Map) {
          return decoded;
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Widget _buildSelectedOptions(Map product) {
    Map? selectedOptions = _getSelectedOptions(product);
    if (selectedOptions == null) {
      return const SizedBox.shrink();
    }
    List selections = selectedOptions['SELECTIONS'] ?? [];
    if (selections.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: selections.whereType<Map>().map((selection) {
        String groupName = '${selection['GROUP_NAME'] ?? 'Option'}';
        String optionName = '${selection['OPTION_NAME'] ?? ''}';
        if (optionName.isEmpty) {
          return const SizedBox.shrink();
        }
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
    dynamic existing = product[CartLineKeyUtil.cartLineKeyField];
    if (existing != null && '$existing'.isNotEmpty) {
      return '$existing';
    }
    Map? selectedOptions = _getSelectedOptions(product);
    if (selectedOptions == null) return null;
    List selections = selectedOptions['SELECTIONS'] ?? [];
    List optionIds = selections
        .whereType<Map>()
        .map((selection) => selection['OPTION_ID'])
        .where((id) => id != null)
        .toList();
    if (optionIds.isEmpty) return null;
    dynamic itemId = product['CUST_ORDER_DETAIL_ITEM_ID'];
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
    String? cartItemsBaseDataKey = widget.cubit?.getData(
      key: "\${cart.cartItemsBaseDataKey}",
      widgetArgs: {},
    );
    List products =
        widget.cubit?.getData(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          widgetArgs: {},
        ) ??
        [];
    if (products.isEmpty) {
      Center(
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
            child: Row(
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
                      // const SizedBox(height: 2),
                      (product['COMBO_ITEMS'] != null &&
                              product['COMBO_ITEMS'].isNotEmpty)
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: (product['COMBO_ITEMS'] as List)
                                  .map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(top: 0),
                                      child: MiText.internal(
                                        cubit: widget.cubit!,
                                        widgetArgs: widget.widgetArgs,
                                        text:
                                            "${item['COMBO_ITEM_NAME']} x${item['COMBO_QTY']}",
                                        style: 'bodyMedium',
                                        color: 't4',
                                      ),
                                    ),
                                  )
                                  .toList(),
                            )
                          : const SizedBox.shrink(),
                      _buildSelectedOptions(product),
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
                              String? cartLineKey = _resolveCartLineKey(
                                product,
                              );
                              Map decrementAction = {
                                "actionType": "cartAction",
                                "actionName": "decrement",
                                "product": product,
                                if (cartLineKey != null)
                                  "cartLineKey": cartLineKey,
                              };
                              widget.cubit?.invokeAction(
                                action: decrementAction,
                                widgetArgs: widget.widgetArgs,
                              );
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
                  child: MiText.internal(
                    cubit: widget.cubit!,
                    widgetArgs: widget.widgetArgs,
                    text: 'x${product['CUST_ORDER_DETAIL_QTY']}',
                    style: 'bodyMedium',
                    color: 'tertiary',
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
                              String? cartLineKey = _resolveCartLineKey(
                                product,
                              );
                              Map incrementAction = {
                                "actionType": "cartAction",
                                "actionName": "increment",
                                "product": product,
                                if (cartLineKey != null)
                                  "cartLineKey": cartLineKey,
                              };
                              widget.cubit?.invokeAction(
                                action: incrementAction,
                                widgetArgs: widget.widgetArgs,
                              );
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
                MiText.internal(
                  cubit: widget.cubit!,
                  widgetArgs: widget.widgetArgs,
                  text: '₹ ${product['CUST_ORDER_DETAIL_ITEM_PRICE']}',
                  style: 'bodyMedium',
                  color: 't1',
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
