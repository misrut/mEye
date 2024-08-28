import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:printing/printing.dart';

class PrintUtil {
  static Map sample = {};

  static Future<void> print(Map config) async {
    // final font = await PdfGoogleFonts.courierPrimeRegular();
    // final doc = Document();
  }

  static Future<void> printOrderInvoice({
    required Map config,
    required Map orderData,
    required Map merchData,
  }) async {
    Printing.layoutPdf(
      format: PdfPageFormat.a6,
      onLayout: (PdfPageFormat format) async => await _generatePdf(
        format: format,
        config: config,
        orderData: orderData,
        merchData: merchData,
      ),
    );
  }

  static Future<Uint8List> _generatePdf({
    required PdfPageFormat format,
    required Map config,
    required Map orderData,
    required Map merchData,
  }) async {
    final fontRegular = await PdfGoogleFonts.courierPrimeRegular();
    final fontBold = await PdfGoogleFonts.courierPrimeBold();
    final pdf = Document(
      theme: ThemeData.withFont(
        base: fontRegular,
        bold: fontBold,
      ),
    );
    pdf.addPage(
      Page(
        pageFormat: format,
        build: (Context context) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: LayoutBuilder(
              builder: (Context context, BoxConstraints? constraints) {
                return SizedBox(
                  width: constraints?.maxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            merchData['MERCH_NAME'],
                            style: TextStyle(
                                fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                          if (merchData['ADDR_LN_1'] != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    "${merchData['ADDR_LN_1']}",
                                    style: const TextStyle(fontSize: 10),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          if (merchData['ADDR_LN_2'] != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    "${merchData['ADDR_LN_2']}",
                                    style: const TextStyle(fontSize: 10),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          if (merchData['ADDR_LN_3'] != null)
                            Text(
                              merchData['ADDR_LN_3'],
                              style: const TextStyle(fontSize: 10),
                              textAlign: TextAlign.center,
                            ),
                          if (merchData['PIN'] != null)
                            Text(
                              "Pincode: ${merchData['PIN']}",
                              style: const TextStyle(fontSize: 10),
                            ),
                          if (merchData['MERCH_PHONE'] != null)
                            Text(
                              "${merchData['MERCH_PHONE']}",
                              style: const TextStyle(fontSize: 10),
                            ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order ID: ${orderData['CUST_ORDER_ID']}",
                            style: const TextStyle(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Date: ${DateFormat("dd-MM-yyyy").format(DateTime.parse(orderData['CUST_ORDER_CREATED_DATE']))}",
                            style: const TextStyle(
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            "Time: ${DateFormat.Hms().format(DateTime.parse(orderData['CUST_ORDER_CREATED_DATE']))}",
                            style: const TextStyle(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Divider(thickness: 0.5),
                      _buildRow('Qty', 'Item', 'Price', 'Amount'),
                      Divider(thickness: 0.5),
                      for (var item in (orderData['ITEMS'] ?? []))
                        _buildRow(
                            "${item['CUST_ORDER_DETAIL_QTY']}",
                            "${item['CUST_ORDER_DETAIL_ITEM_NAME']}",
                            "${item['CUST_ORDER_DETAIL_ITEM_PRICE']}",
                            "${(item['CUST_ORDER_DETAIL_ITEM_PRICE'] ?? 0) * (item['CUST_ORDER_DETAIL_QTY'] ?? 0)}"),
                      Divider(thickness: 0.5),
                      _buildSummaryRow(
                          'Sub Total:', "${orderData['CUST_ORDER_SUBTOTAL']}"),
                      SizedBox(height: 4),
                      _buildSummaryRow('Discounts:',
                          "${orderData['CUST_ORDER_TOTAL_DISCOUNT']}"),
                      SizedBox(height: 4),
                      for (var charge in (orderData['CHARGE'] ?? []))
                        if (charge['ITEM_CHARGE'] != null &&
                            charge['ITEM_CHARGE'] != 0)
                          _buildSummaryRow(
                              '${charge['CHARGE_GROUP'] ?? "Other Charge"}',
                              "${charge['ITEM_CHARGE']}"),
                      _buildSummaryRow('Charges Total:',
                          "${orderData['CUST_ORDER_TOTAL_CHARGE']}"),
                      SizedBox(height: 4),
                      _buildSummaryRow(
                          "Total:", "${orderData['CUST_ORDER_TOTAL_PRICE']}",
                          isBold: true),
                      Divider(thickness: 0.5),
                      if (merchData['MERCH_GST_DETAIL'] != null)
                        Text(
                          "GSTIN - ${merchData['MERCH_GST_DETAIL']}",
                          style: const TextStyle(fontSize: 10),
                        ),
                      SizedBox(height: 10),
                      Center(
                        child: Text(
                          'Thank You... Visit Again',
                          style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
    return await pdf.save();
  }

  static Widget _buildRow(
    String text1,
    String text2,
    String text3,
    String text4,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                text1,
                style: const TextStyle(
                  fontSize: 10,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                text2,
                style: const TextStyle(
                  fontSize: 10,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                text3,
                style: const TextStyle(
                  fontSize: 10,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                text4,
                style: const TextStyle(
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildSummaryRow(String label, String amount,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                label,
                style: isBold
                    ? TextStyle(fontSize: 10, fontWeight: FontWeight.bold)
                    : const TextStyle(fontSize: 10),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                amount,
                style: isBold
                    ? TextStyle(fontSize: 14, fontWeight: FontWeight.bold)
                    : const TextStyle(fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget buildDashedLine({
//   double dashHeight = 1,
//   double dashWith = 8,
//   double fillRate = 0.5,
//   Axis direction = Axis.horizontal,
// }) {
//   return LayoutBuilder(
//     builder: (context, constraints) {
//       final boxSize = direction == Axis.horizontal
//           ? constraints?.constrainWidth() ?? 0
//           : constraints?.constrainHeight() ?? 0;
//       final dCount = (boxSize * fillRate / dashWith).floor();
//       return Flex(
//         children: List.generate(dCount, (_) {
//           return SizedBox(
//             width: direction == Axis.horizontal ? dashWith : dashHeight,
//             height: direction == Axis.horizontal ? dashHeight : dashWith,
//             child: DecoratedBox(
//               decoration: const BoxDecoration(color: PdfColors.black),
//             ),
//           );
//         }),
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         direction: direction,
//       );
//     },
//   );
// }
