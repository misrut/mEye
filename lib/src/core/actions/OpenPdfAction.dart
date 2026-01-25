import 'dart:convert';
import 'dart:typed_data';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';

class OpenPdfAction extends MiAction {
  static const String actionType = 'openpdf';

  const OpenPdfAction();

  @override
  Future<Map> execute(
      MiCubit cubit, Map? widgetArgs, Map action, Map data) async {
    print("--------------------------------");
    print("DEBUG: OpenPdfAction [Fixed Alignment]");

    String? pdfBase64 = resolve(action['pdfBase64'], cubit, data, widgetArgs);

    String mode = action['mode']?.toString().toLowerCase() ?? 'share';
    int width = int.tryParse(action['width']?.toString() ?? '58') ?? 58;
    String name = action['pdfName'] ?? 'receipt.pdf';

    print("DEBUG: Mode: $mode | Width: $width mm");

    if (pdfBase64 != null && pdfBase64.isNotEmpty) {
      try {
        Uint8List pdfBytes = base64.decode(pdfBase64);

        if (mode == 'print') {
          // --- PRINT MODE - DIRECT RENDERING ---

          await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => pdfBytes,
            name: 'Bill_Print',
            // Don't specify format - use the PDF's embedded dimensions
          );
        } else {
          // --- SHARE MODE ---
          await Printing.sharePdf(
            bytes: pdfBytes,
            filename: name,
          );
        }
      } catch (e) {
        print("DEBUG ERROR: $e");
      }
    } else {
      print("DEBUG: pdfBase64 was null");
    }

    return data;
  }
}
