import 'package:dio/dio.dart';
import 'package:meye/meye.dart';

class MyAPIRepository extends APIRepository {
  MyAPIRepository({
    required super.storageRepository,
    super.authRepository,
    required super.apiBaseUrls,
    required super.apiBaseUrlPath,
    required super.apiBaseUrlName,
    required super.assetBaseUrls,
    required super.assetBaseUrlPath,
    required super.assetBaseUrlName,
    required super.publicBaseUrls,
    required super.publicBaseUrlPath,
    required super.publicBaseUrlName,
    super.timeout,
    super.tokenKey,
  });

  @override
  Future<Map> post({
    String? baseUrl,
    required String path,
    String? apiBaseUrlName,
    Map? data,
    Map? customHeaders,
    bool includeHeadersInResponse = false,
  }) async {
    try {
      return await super.post(
        baseUrl: baseUrl,
        path: path,
        apiBaseUrlName: apiBaseUrlName,
        data: data,
        customHeaders: customHeaders,
        includeHeadersInResponse: includeHeadersInResponse,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await authRepository?.signOut();
      }
      rethrow;
    }
  }
}
