import 'dart:convert';
import 'dart:typed_data';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:printing/printing.dart';

class OpenPdfAction extends MiAction {
  static const String actionType = 'openpdf';

  const OpenPdfAction();

  @override
  Future<Map> execute(
      MiCubit cubit, Map? widgetArgs, Map action, Map data) async {
    String? pdfBase64 = resolve(action['pdfBase64'], cubit, data, widgetArgs);
    String mode = action['mode']?.toString().toLowerCase() ?? 'share';
    String name = action['pdfName'] ?? 'document.pdf';

    if (pdfBase64 != null && pdfBase64.isNotEmpty) {
      try {
        Uint8List pdfBytes = base64.decode(pdfBase64);

        if (mode == 'print') {
          await Printing.layoutPdf(
            onLayout: (_) async => pdfBytes,
            name: name,
          );
        } else {
          await Printing.sharePdf(
            bytes: pdfBytes,
            filename: name,
          );
        }
      } catch (_) {}
    }

    return data;
  }
}
