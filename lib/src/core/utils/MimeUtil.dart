class MimeUtil {
  static const Map<String, String> map = {
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'pdf': 'application/pdf',
    // 'pdf': 'application/pdf',
  };

  static String fromExtension(String extension) {
    return map[extension] ?? '';
  }
}
