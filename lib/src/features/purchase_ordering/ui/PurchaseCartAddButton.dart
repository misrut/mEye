import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class PurchaseCartAddButton extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Map, Map>? productData;
  final ParamDeprecated<bool, bool>? active;

  const PurchaseCartAddButton({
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

  int _getTotalQuantity(Map product) {
    Map productCartMap =
        cubit?.getData(key: "\${cart.productCartMap}", widgetArgs: {}) ?? {};
    if (productCartMap.isEmpty) return 0;

    dynamic productId = product['ITEM_ID'] ?? product['CUST_ORDER_DETAIL_ITEM_ID'];
    if (productId == null) return 0;

    int total = 0;
    for (var entry in productCartMap.values) {
      if (entry is Map) {
        dynamic entryItemId = entry['CUST_ORDER_DETAIL_ITEM_ID'] ?? entry['ITEM_ID'];
        if ('$entryItemId' == '$productId') {
          total += (int.tryParse('${entry['CUST_ORDER_DETAIL_QTY'] ?? 0}') ?? 0);
        }
      }
    }
    return total;
  }

  void _onTap(Map product) {
    cubit?.invokeAction(
      action: {
        "actionType": "purchaseCartAction_showBatchEntry",
        "product": product,
      },
      widgetArgs: widgetArgs,
    );
  }

  @override
  Widget buildWidget(BuildContext context) {
    Map product = resolveParam(productData) ?? {};
    int totalQty = _getTotalQuantity(product);
    final primary = resolveColor('primary') ?? Theme.of(context).primaryColor;

    if (totalQty > 0) {
      return Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: primary, width: 1.2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _onTap(product),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$totalQty in bill',
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.add_circle, color: primary, size: 18),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 36,
      child: OutlinedButton.icon(
        onPressed: () => _onTap(product),
        icon: const Icon(Icons.add, size: 18),
        label: const Text(
          'Add',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
      ),
    );
  }
}

class PurchaseCartAddButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'purchaseCartAddButton';

  const PurchaseCartAddButtonBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return PurchaseCartAddButton(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          ParamDeprecated.nullable<double, num>(component['height'], DoubleHelper.get),
      productData: ParamDeprecated.nullable<Map, Map>(component['productData']),
      active: ParamDeprecated.nullable<bool, bool>(component['active']),
    );
  }
}
