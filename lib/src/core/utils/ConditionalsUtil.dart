import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:misrut_core/src/core/models/MiException.dart';

class ConditionalsUtil {
  static dynamic resolveCondition({
    required Map conditionMap,
    required dynamic Function(String key) getValue,
  }) {
    List condition = conditionMap['condition'];
    List<dynamic> params =
        condition.map((e) => e is String ? getValue(e) : e).toList();
    String operator = params.removeAt(0);
    if (operator == 'match') {
      dynamic returnValue = _handleSwitch(params[0], conditionMap);
      if (returnValue is Map && returnValue['condition'] != null) {
        returnValue = resolveCondition(
          conditionMap: returnValue,
          getValue: getValue,
        );
      }
      return returnValue;
    }
    if (['and', 'or'].contains(operator)) {
      List<bool> results = [];
      for (var param in params) {
        results.add(resolveCondition(conditionMap: {
          'condition': param,
          'true': true,
          'false': false,
        }, getValue: getValue));
      }
      switch (operator) {
        case 'and':
          bool finalResult = results.every((result) => result == true);
          return _returnValue(finalResult, conditionMap, getValue);
        case 'or':
          bool finalResult = results.any((result) => result == true);
          return _returnValue(finalResult, conditionMap, getValue);
        default:
          throw MiException(errorCode: 'Invalid operator: $operator');
      }
    }
    bool result = _getResultOfCondition(operator, params);
    return _returnValue(result, conditionMap, getValue);
  }

  static dynamic _returnValue(
      bool result, Map conditionMap, Function(String key) getValue) {
    dynamic returnValue = result ? conditionMap['true'] : conditionMap['false'];
    if (returnValue is Map && returnValue['condition'] != null) {
      returnValue = resolveCondition(
        conditionMap: returnValue,
        getValue: getValue,
      );
    }
    return returnValue;
  }

  static bool _getResultOfCondition(String operator, List<dynamic> params) {
    return switch (operator) {
      'equalsTo' => params[0] == params[1],
      'notEqualsTo' => params[0] != params[1],
      'smallerThan' => ((params[0] ?? 0) < (params[1] ?? 0)),
      'greaterThan' => ((params[0] ?? 0) > (params[1] ?? 0)),
      'in' => (params[1] as List?)?.contains(params[0]) ?? false,
      'isEmpty' => (params[0] as List?)?.isEmpty ?? true,
      'isNotEmpty' => (params[0] as List?)?.isNotEmpty ?? false,
      'isNull' => params[0] == null,
      'isNotNull' => params[0] != null,
      'platform' => _handlePlatformCondition(params[0]),
      _ => throw MiException(errorCode: ''),
    };
  }

  static dynamic _handlePlatformCondition(dynamic param) {
    String currentPlatform = _getCurrentPlatform();
    if (param == 'mobile') {
      return (currentPlatform == 'ios' || currentPlatform == 'android');
    } else if (param == currentPlatform) {
      return true;
    }
    return false;
  }

  static String _getCurrentPlatform() {
    if (kIsWeb) {
      return 'web';
    } else if (Platform.isAndroid) {
      return 'android';
    } else if (Platform.isIOS) {
      return 'ios';
    } else if (Platform.isMacOS) {
      return 'macos';
    } else if (Platform.isWindows) {
      return 'windows';
    }
    return "Unidentified Platform";
  }

  static dynamic _handleSwitch(dynamic param, Map cases) {
    return cases[param.toString()] ?? cases['default'];
  }
}

// var _eg1 = {
//   'condition': ['equalsTo', 'data1', 'data2'],
//   'true': 'result1',
//   'false': 'result2'
// };

// var _eg11 = {
//   'condition': [
//     'and',
//     ['equalsTo', 'data', 'data'],
//     ['equalsTo', 'data', 'data']
//   ],
//   'true': 'result1',
//   'false': 'result2'
// };

// var _eg2 = {
//   'condition': {
//     'operator': 'and',
//     'left': ['data1', 'equalsTo', 'data2'],
//     'right': ['data3', 'equalsTo', 'data3'],
//   },
//   'true': 'result1',
//   'false': 'result2'
// };

// var _eg3 = {
//   'condition': {
//     'operator': 'and',
//     'left': {
//       'condition': {
//         'operator': 'equalsTo', // '=='
//         'left': 'data1',
//         'right': 'data2'
//       }
//     },
//     'right': {
//       'condition': {
//         'operator': 'smallerThan', // '<'
//         'left': 'data3',
//         'right': 'data4'
//       }
//     },
//     'true': 'result1',
//     'false': 'result2'
//   },
// };
