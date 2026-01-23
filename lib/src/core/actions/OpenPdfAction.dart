import 'dart:convert';
import 'dart:typed_data';
import 'package:misrut_core/src/core/MiAction.dart'; // Adjust path
import 'package:misrut_core/src/core/cubit/MiCubit.dart'; // Adjust path
import 'package:printing/printing.dart'; // Import printing package

class OpenPdfAction extends MiAction {
  static const String actionType = 'openpdf'; // MAKE SURE THIS IS LOWERCASE

  const OpenPdfAction();

  @override
  Future<Map> execute(
      MiCubit cubit, Map? widgetArgs, Map action, Map data) async {
    print("--------------------------------");
    print("DEBUG: OpenPdfAction Triggered!");

    String? pdfBase64 = resolve(action['pdfBase64'], cubit, data, widgetArgs);
    print("DEBUG: PDF Data found? ${pdfBase64 != null}");

    if (pdfBase64 != null && pdfBase64.isNotEmpty) {
      try {
        Uint8List pdfBytes = base64.decode(pdfBase64);
        print("DEBUG: Decoding success. Bytes length: ${pdfBytes.length}");

        await Printing.layoutPdf(
          onLayout: (format) async => pdfBytes,
          name: 'Bill_Print',
        );
        print("DEBUG: Printing layout called");
      } catch (e) {
        print("DEBUG ERROR: $e");
      }
    } else {
      print("DEBUG: pdfBase64 was null or empty");
    }

    print("--------------------------------");
    return data;
  }
}
