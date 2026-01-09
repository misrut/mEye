import 'package:misrut_core/src/core/repositories/APIRepository.dart';

class ImageUrlUtil {
  static String resolve({required String url, required APIRepository? apiRepository}) {
    if (url.startsWith('http') || apiRepository == null) {
      return url;
    }
    return '${apiRepository.assetBaseUrl}${apiRepository.assetBaseUrlPath}/$url';
  }
}
