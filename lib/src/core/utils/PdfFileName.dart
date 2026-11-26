/// File name for a PDF opened or shared by mEye actions (OpenPdfAction, ShareAction).
///
/// Kept free of Flutter and plugin imports so it can be unit-tested on its own.
/// "document.pdf" when empty; ".pdf" added when missing.
class PdfFileName {
  const PdfFileName._();

  static String of(dynamic raw) {
    final String name = raw?.toString().trim() ?? '';
    if (name.isEmpty) return 'document.pdf';
    return name.toLowerCase().endsWith('.pdf') ? name : '$name.pdf';
  }
}
