import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:meye/src/core/config/MiDataKeys.dart';
import 'package:meye/src/core/exception/IMiExceptionHandler.dart';
import 'package:meye/src/core/exception/MiExceptionHandler.dart';
import 'package:meye/src/core/models/MiException.dart';
import 'package:meye/src/core/repositories/IMiReportingRepository.dart';
import 'package:meye/src/features/auth/repositories/IAuthRepository.dart';
import 'package:meye/src/core/repositories/StorageRepository.dart';

class APIRepository {
  final StorageRepository _storageRepository;
  final IAuthRepository? _authRepository;
  final IMiReportingRepository? _crashRepository;
  final IMiExceptionHandler _exceptionHandler;
  final MiDataKeys _dataKeys;

  final Map _apiBaseUrls;
  final String _apiBaseUrlName;
  final String _apiBaseUrlPath;
  final Map _assetBaseUrls;
  final String _assetBaseUrlName;
  final String _assetBaseUrlPath;
  final Map _publicBaseUrls;
  final String _publicBaseUrlName;
  final String _publicBaseUrlPath;

  final Map _extraApiDataKeyMap;
  String _token;
  final String? _tokenKey;
  final int _timeout;

  Dio dio;

  APIRepository({
    required StorageRepository storageRepository,
    IAuthRepository? authRepository,
    IMiReportingRepository? crashRepository,
    IMiExceptionHandler exceptionHandler = const MiExceptionHandler(),
    MiDataKeys dataKeys = const MiDataKeys(),
    Map extraApiDataKeyMap = const {},
    required Map apiBaseUrls,
    required String apiBaseUrlPath,
    required String apiBaseUrlName,
    required Map assetBaseUrls,
    required String assetBaseUrlPath,
    required String assetBaseUrlName,
    required Map publicBaseUrls,
    required String publicBaseUrlPath,
    required String publicBaseUrlName,
    String token = '',
    String? tokenKey,
    int timeout = 30,
  })  : _storageRepository = storageRepository,
        _authRepository = authRepository,
        _exceptionHandler = exceptionHandler,
        _dataKeys = dataKeys,
        _extraApiDataKeyMap = extraApiDataKeyMap,
        _apiBaseUrls = apiBaseUrls,
        _apiBaseUrlName = apiBaseUrlName,
        _apiBaseUrlPath = apiBaseUrlPath,
        _assetBaseUrls = assetBaseUrls,
        _assetBaseUrlPath = assetBaseUrlPath,
        _assetBaseUrlName = assetBaseUrlName,
        _publicBaseUrls = publicBaseUrls,
        _publicBaseUrlPath = publicBaseUrlPath,
        _publicBaseUrlName = publicBaseUrlName,
        _token = token,
        _tokenKey = tokenKey,
        _timeout = timeout,
        _crashRepository = crashRepository,
        dio = Dio(
          BaseOptions(
            headers: tokenKey != null ? {tokenKey: token} : {},
            receiveTimeout: Duration(seconds: timeout),
          ),
        );

  String get token => _token;
  Map get extraApiDataKeyMap => _extraApiDataKeyMap;
  IMiExceptionHandler get exceptionHandler => _exceptionHandler;

  /// Exposed for subclasses that use super only (e.g. MyAPIRepository).
  Map get apiBaseUrls => _apiBaseUrls;
  String get apiBaseUrlName => _apiBaseUrlName;
  IAuthRepository? get authRepository => _authRepository;
  IMiReportingRepository? get crashRepository => _crashRepository;

  String get apiBaseUrl => _apiBaseUrls[_apiBaseUrlName];
  String get apiBaseUrlPath => _apiBaseUrlPath;
  String get assetBaseUrl => _assetBaseUrls[_assetBaseUrlName];
  String get assetBaseUrlPath => _assetBaseUrlPath;
  String get publicBaseUrl => _publicBaseUrls[_publicBaseUrlName];
  String get publicBaseUrlPath => _publicBaseUrlPath;

  Future<void> updateToken(String token) async {
    _token = token;
    await _storageRepository.write(key: _dataKeys.tokenStorageKey, value: _token);
    dio = Dio(
      BaseOptions(
        headers: _tokenKey != null ? {_tokenKey!: _token} : null,
        receiveTimeout: Duration(seconds: _timeout),
      ),
    );
  }

  Future<void> setTokenFromStorage() async {
    _token = (await _storageRepository.get(key: _dataKeys.tokenStorageKey))!;
    dio = Dio(
      BaseOptions(
        headers: _tokenKey != null ? {_tokenKey!: _token} : null,
        receiveTimeout: Duration(seconds: _timeout),
      ),
    );
  }

  void clear() {
    _storageRepository.delete(key: _dataKeys.tokenStorageKey);
    _token = '';
    dio = Dio(
      BaseOptions(
        headers: _tokenKey != null ? {_tokenKey!: _token} : null,
        receiveTimeout: Duration(seconds: _timeout),
      ),
    );
  }

  Future<Map> post({
    String? baseUrl,
    required String path,
    String? apiBaseUrlName,
    Map? data,
    Map? customHeaders,
    bool includeHeadersInResponse = false,
  }) async {
    try {
      if (baseUrl == null) {
        dio.options.baseUrl =
            _apiBaseUrls[apiBaseUrlName ?? _apiBaseUrlName] + _apiBaseUrlPath;
      } else {
        dio.options.baseUrl = baseUrl;
      }
      Response response = await dio.post(
        path,
        data: data,
        options: Options(
          headers: customHeaders?.cast<String, dynamic>(),
        ),
      );
      if (response.statusCode == 200) {
        Map? responseData;
        if (response.data is String &&
            (response.data as String).startsWith('{')) {
          responseData = jsonDecode(response.data);
        } else {
          responseData = response.data;
        }
        if (responseData != null &&
            responseData[_exceptionHandler.statusCodeKey] ==
                _exceptionHandler.successCode) {
          if (includeHeadersInResponse) {
            responseData['HEADERS'] = response.headers.map;
          }
          return responseData;
        }
        return handleErrorResponse(responseData!);
      }
      throw MiException(errorCode: '???');
    } catch (e, stackTrace) {
      await _crashRepository?.log("API Call Failed: ${e.toString()}");
      await _crashRepository?.reportError(e, stackTrace: stackTrace);
      if (e is MiException) {
        rethrow;
      }
      if (e is DioException) {
        if (e.response?.statusCode == 403) {
          _authRepository?.signOut();
          throw MiException(errorCode: "MIS-ERR-403", data: e);
        }
      }
      throw MiException(errorCode: e.toString(), data: e);
    }
  }

  dynamic handleErrorResponse(Map data) {
    _exceptionHandler.handleErrorResponse(data);
    return data;
  }
}
