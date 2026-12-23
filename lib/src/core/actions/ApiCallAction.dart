import 'package:flutter/material.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/exception/SnackbarException.dart';
import 'package:meye/src/core/models/MiException.dart';
import 'package:meye/src/core/utils/DataUtil.dart';

/// if api's status code is not 200
///     errorScreen will be shown
/// if api's status code is 200
///     if status code in statusCodeKey is successCode
///         next action will be executed
///     if status code in statusCodeKey is not successCode
///         if errorAction is defined in errorHandling
///             state changes of this action and
///             all previous actions will be saved,
///             errorAction will be executed
///         else
///             default snackbar will be shown with error message

class ApiCallAction extends MiAction {
  static bool _refreshingCart = false;

  static const String actionType = 'apiCall';

  const ApiCallAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    try {
      BuildContext context = cubit.context;
      Map rawApiData = resolve(action['data'], cubit, data, widgetArgs,
              deep: true, canReturnNull: true) ??
          {};
      Map apiData = {};
      rawApiData.forEach((k, v) {
        String keyStr = k.toString();
        if (keyStr.startsWith(r'${') && keyStr.endsWith('}')) {
          keyStr = keyStr.substring(2, keyStr.length - 1);
        }
        apiData[keyStr] = v;
      });
      Map? customHeaders = (resolve(
              action['customHeaders'], cubit, data, widgetArgs,
              deep: true, canReturnNull: true) as Map<dynamic, dynamic>?)
          ?.map((key, value) => MapEntry(
                key.toString(),
                value,
              ));
      if (cubit.apiRepository.extraApiDataKeyMap.isNotEmpty) {
        for (var e in cubit.apiRepository.extraApiDataKeyMap.entries) {
          apiData[e.key] = action[e.value] ?? apiData[e.key];
        }
      }
      late Map response;
      if (action['waitForResponse'] != false) {
        response = await cubit.apiRepository.post(
          path: action['path']!,
          apiBaseUrlName: action['apiBaseUrlName'],
          baseUrl: action['baseUrl'],
          data: apiData,
          customHeaders: customHeaders,
          includeHeadersInResponse: action['includeHeadersInResponse'] ?? false,
        );
        String statusCodeKey =
            cubit.apiRepository.exceptionHandler.statusCodeKey;
        String successCode = cubit.apiRepository.exceptionHandler.successCode;
        final bool isSuccess = response[statusCodeKey] == successCode ||
            response['success'] == true;
        if (isSuccess) {
          dynamic finalStateData;
          String? stateKey = action['stateKey'];
          if (action['innerKey'] != null && context.mounted) {
            finalStateData = DataUtil.getValue(
              key: action['innerKey'],
              data: response,
              extraArgs: {},
              context: context,
            );
          } else {
            finalStateData = response;
          }
          if (stateKey != null) {
            DataUtil.updateValue(
              key: stateKey,
              value: finalStateData,
              data: data,
              extraArgs: {},
            );
          }
          return data;
        }
        await handleError(cubit, widgetArgs, action, data, response, apiData);
        throw MiException(errorCode: response[statusCodeKey], data: response);
      } else {
        cubit.apiRepository.post(
          path: action['path']!,
          apiBaseUrlName: action['apiBaseUrlName'],
          baseUrl: action['baseUrl'],
          data: apiData,
          customHeaders: customHeaders,
          includeHeadersInResponse: action['includeHeadersInResponse'] ?? false,
        );
        return data;
      }
    } catch (e, stackTrace) {
      Map apiData = resolve(action['data'], cubit, data, widgetArgs,
              deep: true, canReturnNull: true) ??
          {};
      await cubit.reportingRepository?.log(
          "API Call Action Error: ${e.toString()}, API Action was: ${action.toString()} and data was API DATA : ${apiData.toString()}");
      await cubit.reportingRepository
          ?.reportError(e, stackTrace: stackTrace, fatal: true);
      rethrow;
    }
  }

  Future<void> handleError(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
    Map response,
    Map<dynamic, dynamic> apiData,
  ) async {
    String statusCodeKey = cubit.apiRepository.exceptionHandler.statusCodeKey;
    String statusMessageKey =
        cubit.apiRepository.exceptionHandler.statusMessageKey;
    await cubit.reportingRepository?.log(
        "API ERROR: Was executing action: ${action.toString()}, with api data: ${apiData.toString()}, got response: ${response.toString()}");
    if (action['errorHandling'] != null) {
      Map errorHandling = action['errorHandling'];
      if (errorHandling[response[statusCodeKey]] != null) {
        dynamic errorAction = errorHandling[response[statusCodeKey]];
        await cubit.invokeAction(
          action: errorAction,
          stateData: data,
          widgetArgs: widgetArgs,
        );
        return;
      }
    }
    // Cart items went out of stock after they were added: re-run the cart review so the lines
    // are re-flagged (SOLD_OUT), then fall through to the generic snackbar. The guard stops a
    // review that itself fails with this code from looping.
    if (response[statusCodeKey] == "MIS-ERR-ITEMS-UNAVAILABLE" &&
        !_refreshingCart) {
      _refreshingCart = true;
      try {
        await cubit.invokeAction(
          action: {"actionType": "cartAction", "actionName": "review"},
          widgetArgs: widgetArgs,
        );
      } catch (_) {
        // the snackbar below is still shown
      } finally {
        _refreshingCart = false;
      }
    }
    // show snackbar
    throw SnackbarException(
        errorCode: response[statusCodeKey],
        message: response[statusMessageKey] ?? 'Something went wrong!',
        data: response);
  }
}
