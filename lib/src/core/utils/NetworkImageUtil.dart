class ImageUrlUtil {
  static String resolve({required String url, required String baseUrl}) {
    if (url.startsWith('http')) {
      return url;
    }
    return '$baseUrl/assets/img/$url';
  }
}
