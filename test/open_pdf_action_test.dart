// L1 (foodla DevPlans/shipping-labels/senior-review-before-go-live.md): openpdf's pdfName is resolved like other keys and
// normalised by PdfFileName. The rendering paths (print dialog, share, download) need a device and are checked by hand.
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/utils/PdfFileName.dart';

void main() {
  test('pdfName becomes a .pdf file name', () {
    expect(PdfFileName.of('Label_4761'), 'Label_4761.pdf');
    expect(PdfFileName.of('Label_4761.pdf'), 'Label_4761.pdf');
    expect(PdfFileName.of('Invoice.PDF'), 'Invoice.PDF');
    expect(PdfFileName.of('  '), 'document.pdf');
    expect(PdfFileName.of(null), 'document.pdf');
  });
}
