import 'dart:convert';
import 'dart:typed_data';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/exception/SnackbarException.dart';
import 'package:meye/src/core/utils/PdfFileName.dart';
import 'package:printing/printing.dart';

/// Opens a base64 PDF: `mode: "print"` shows the print dialog, any other mode
/// (default `share`) opens the share sheet on mobile and downloads on web.
///
/// Keys: `pdfBase64` (required), `mode`, `pdfName` (may use `${...}`
/// bindings; ".pdf" is added when missing), `errorMessage` (snackbar text when
/// the PDF is missing or cannot be opened).
///
/// Shipping labels review (DevPlans/shipping-labels/senior-review-before-go-live.md):
/// - L1: `pdfName` is resolved like every other key, so `Label_${DATA.DISPLAY_NO}`
///   works. It used to be read raw, so a binding was used literally.
/// - L2: a missing, empty or broken PDF shows a snackbar instead of silently
///   doing nothing. It used to swallow every error (`catch (_) {}`).
class OpenPdfAction extends MiAction {
  static const String actionType = 'openpdf';
  static const String defaultErrorMessage = 'The PDF could not be opened.';

  const OpenPdfAction();

  @override
  Future<Map> execute(
      MiCubit cubit, Map? widgetArgs, Map action, Map data) async {
    String? pdfBase64 = resolve(action['pdfBase64'], cubit, data, widgetArgs);
    String mode = action['mode']?.toString().toLowerCase() ?? 'share';
    String name = PdfFileName.of(resolve(action['pdfName'], cubit, data, widgetArgs));
    String errorMessage =
        resolve(action['errorMessage'], cubit, data, widgetArgs)?.toString() ??
            defaultErrorMessage;

    if (pdfBase64 == null || pdfBase64.isEmpty) {
      throw SnackbarException(message: errorMessage);
    }

    Uint8List pdfBytes;
    try {
      pdfBytes = base64.decode(pdfBase64);
    } catch (_) {
      throw SnackbarException(message: errorMessage);
    }

    try {
      if (mode == 'print') {
        // Returns false when the user cancels the dialog; that is not an error.
        await Printing.layoutPdf(onLayout: (_) async => pdfBytes, name: name);
      } else {
        await Printing.sharePdf(bytes: pdfBytes, filename: name);
      }
    } catch (_) {
      throw SnackbarException(message: errorMessage);
    }

    return data;
  }
}
