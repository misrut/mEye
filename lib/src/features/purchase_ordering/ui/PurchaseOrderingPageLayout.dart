import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:meye/src/features/list/ui/NestedListPageLayout/NestedListPageLayout.dart';

class PurchaseOrderingPageLayout extends NestedListPageLayout {
  final Param<dynamic, dynamic> pageConfig = const Param('pageConfig');
  final GlobalKey _billSummaryKey = GlobalKey();

  @override
  Param<Color, String> get bgColor =>
      const Param('bgColor', defaultValue: "white");

  static const String componentName = 'purchaseOrderingPageLayout';
  static const String typeValue = 'purchaseOrdering';

  @override
  String get getComponentName => componentName;

  PurchaseOrderingPageLayout({
    super.key,
    required super.componentConfig,
  });

  PurchaseOrderingPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  @override
  double get bottomPadding {
    final double width = MediaQuery.sizeOf(cubit!.context).width;
    if (DrawerRepository.usePermanentSidebar(
        ResponsiveBuilder.getLayoutType(width))) {
      return 40;
    }
    return 360;
  }

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = ResponsiveBuilder.getLayoutType(constraints.maxWidth);
        if (layout == LayoutType.compact) {
          return page;
        }
        final Widget pane = _buildBillSummaryPane(_paneWidthFor(layout));
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: page),
            pane,
          ],
        );
      },
    );
  }

  double _paneWidthFor(LayoutType layout) {
    switch (layout) {
      case LayoutType.medium:
        return 280;
      case LayoutType.expanded:
        return 340;
      case LayoutType.large:
      case LayoutType.extraLarge:
        return 400;
      default:
        return 340;
    }
  }

  @override
  List<Widget> buildPopups({
    required BuildContext context,
    required MiState state,
    required BoxConstraints constraints,
  }) {
    final layout = ResponsiveBuilder.getLayoutType(constraints.maxWidth);
    if (layout != LayoutType.compact) {
      return [];
    }

    return [
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          key: _billSummaryKey,
          constraints: BoxConstraints(
            maxHeight: constraints.maxHeight * 0.55,
          ),
          child: _buildBillSummaryDrawer(),
        ),
      ),
    ];
  }

  Widget _buildBillSummaryDrawer() {
    return Container(
      decoration: BoxDecoration(
        color: resolveColor('surface') ?? Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
        border: Border.all(
          color: resolveColor('surfaceContainerHigh') ?? Colors.grey.shade300,
        ),
      ),
      child: _buildBillSummaryContent(),
    );
  }

  Widget _buildBillSummaryPane(double width) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: resolveColor('surface') ?? Colors.white,
        border: Border(
          left: BorderSide(
            color: resolveColor('surfaceContainerHigh') ?? Colors.grey.shade300,
          ),
        ),
      ),
      child: _buildBillSummaryContent(),
    );
  }

  Widget _buildBillSummaryContent() {
    List items = cubit?.getData(key: "\${cartBaseData.ITEMS}", widgetArgs: widgetArgs) ?? [];
    int totalQty = 0;
    double totalAmount = 0.0;
    for (var item in items) {
      if (item is Map) {
        int q = int.tryParse('${item['QTY'] ?? item['CUST_ORDER_DETAIL_QTY'] ?? 0}') ?? 0;
        double p = double.tryParse('${item['ITEM_PRICE'] ?? item['CUST_ORDER_DETAIL_ITEM_PRICE'] ?? 0}') ?? 0.0;
        totalQty += q;
        totalAmount += (q * p);
      }
    }

    final primary = resolveColor('primary') ?? Theme.of(cubit!.context).primaryColor;

    return Column(
      children: [
        Container(
          height: 48,
          width: double.infinity,
          decoration: BoxDecoration(
            color: resolveColor('primaryContainer') ?? primary.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.receipt_long_rounded, size: 20, color: primary),
              const SizedBox(width: 8),
              Text(
                "Purchase Bill Summary",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${items.length} batch(es)",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          "No batches added yet.",
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Tap 'Add' on any item to enter batch & qty",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 16),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final String name = item['CUST_ORDER_DETAIL_ITEM_NAME'] ??
                        item['ITEM_NAME'] ??
                        'Product';
                    final String batchCode = item['CUST_ORDER_DETAIL_BATCH_CODE'] ?? 'B-1';
                    final int qty = int.tryParse('${item['CUST_ORDER_DETAIL_QTY'] ?? 0}') ?? 0;
                    final String? expiry = item['CUST_ORDER_DETAIL_EXPIRY_DATE'];
                    final String? lineKey = item[CartLineKeyUtil.cartLineKeyField];

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              cubit?.invokeAction(
                                action: {
                                  "actionType":
                                      "purchaseCartAction_showBatchEntry",
                                  "product": item,
                                  "cartLineKey": lineKey,
                                },
                                widgetArgs: widgetArgs,
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    if (batchCode != 'DEFAULT')
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blueGrey.shade50,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: Colors.blueGrey.shade200),
                                      ),
                                      child: Text(
                                        'Batch: $batchCode',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.blueGrey.shade800,
                                        ),
                                      ),
                                    ),
                                    if (expiry != null && expiry.isNotEmpty) ...[
                                      const SizedBox(width: 6),
                                      Text(
                                        'Exp: $expiry',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Qty: $qty',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            InkWell(
                              onTap: () {
                                cubit?.invokeAction(
                                  action: {
                                    "actionType":
                                        "purchaseCartAction_removeBatchEntry",
                                    "cartLineKey": lineKey,
                                  },
                                  widgetArgs: widgetArgs,
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            children: [
              if (items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Estimated Total:',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '₹${totalAmount.toStringAsFixed(2)} ($totalQty units)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: items.isNotEmpty
                      ? () {
                          cubit?.invokeAction(
                            action: {"actionType": "proceedToConfirmOrder"},
                            widgetArgs: widgetArgs,
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Proceed to Bill Details",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
