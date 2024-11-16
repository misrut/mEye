import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:misrut_core/src/core/exception/IMiExceptionHandler.dart';
import 'package:misrut_core/src/core/exception/MiExceptionHandler.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/core/repositories/IMiReportingRepository.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';

class APIRepository {
  final StorageRepository _storageRepository;
  final IAuthRepository? _authRepository;
  final IMiReportingRepository? _crashRepository;
  final IMiExceptionHandler _exceptionHandler;

  final Map _baseUrls;
  final String _baseUrlName;
  final String _baseUrlApiPath;
  final Map _extraApiDataKeyMap;
  String _token;
  final String? _tokenKey;
  final int _timeout;

  Dio _dio;

  APIRepository({
    required StorageRepository storageRepository,
    IAuthRepository? authRepository,
    IMiReportingRepository? crashRepository,
    IMiExceptionHandler exceptionHandler = const MiExceptionHandler(),
    Map extraApiDataKeyMap = const {},
    required Map baseUrls,
    required String baseUrlName,
    required String baseUrlApiPath,
    String token = '',
    String? tokenKey,
    int timeout = 30,
  })  : _storageRepository = storageRepository,
        _authRepository = authRepository,
        _exceptionHandler = exceptionHandler,
        _extraApiDataKeyMap = extraApiDataKeyMap,
        _baseUrls = baseUrls,
        _baseUrlName = baseUrlName,
        _baseUrlApiPath = baseUrlApiPath,
        _token = token,
        _tokenKey = tokenKey,
        _timeout = timeout,
        _crashRepository = crashRepository,
        _dio = Dio(
          BaseOptions(
            headers: tokenKey != null ? {tokenKey: token} : {},
            receiveTimeout: Duration(seconds: timeout),
          ),
        );

  String get token => _token;
  Map get extraApiDataKeyMap => _extraApiDataKeyMap;
  IMiExceptionHandler get exceptionHandler => _exceptionHandler;
  String get baseUrl => _baseUrls[_baseUrlName];

  Future<void> updateToken(String token) async {
    _token = token;
    await _storageRepository.write(key: 'TOKEN', value: _token);
    _dio = Dio(
      BaseOptions(
        headers: _tokenKey != null ? {_tokenKey!: _token} : null,
        receiveTimeout: Duration(seconds: _timeout),
      ),
    );
  }

  Future<void> setTokenFromStorage() async {
    _token = (await _storageRepository.get(key: 'TOKEN'))!;
    _dio = Dio(
      BaseOptions(
        headers: _tokenKey != null ? {_tokenKey!: _token} : null,
        receiveTimeout: Duration(seconds: _timeout),
      ),
    );
  }

  void clear() {
    _storageRepository.delete(key: 'TOKEN');
    _token = '';
    _dio = Dio(
      BaseOptions(
        headers: _tokenKey != null ? {_tokenKey!: _token} : null,
        receiveTimeout: Duration(seconds: _timeout),
      ),
    );
  }

  Future<Map> post({
    String? baseUrl,
    required String path,
    String? baseUrlName,
    Map? data,
    Map? customHeaders,
    bool includeHeadersInResponse = false,
  }) async {
    try {
      if (baseUrl == null) {
        _dio.options.baseUrl =
            _baseUrls[baseUrlName ?? _baseUrlName] + _baseUrlApiPath;
      } else {
        _dio.options.baseUrl = baseUrl;
      }
      Response response = await _dio.post(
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
