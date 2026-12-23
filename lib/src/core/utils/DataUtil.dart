import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meye/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:meye/src/core/repositories/StorageRepository.dart';
import 'package:meye/src/core/repositories/IUserRepository.dart';

class DataUtil {
  const DataUtil();

  static final RegExp _placeholderPattern = RegExp(r'\${(.*?)}');

  static String extractKey({
    required String key,
  }) {
    if (key.startsWith(r"$")) {
      return key.substring(2, key.length - 1);
    }
    return key;
  }

  static dynamic getValue({
    required String? key,
    required Map? data,
    required Map? extraArgs,
    required BuildContext context,
    bool canReturnNull = true,
  }) {
    try {
      if (data != null && key != null) {
        Iterable<RegExpMatch> matches = _placeholderPattern.allMatches(key);
        if (matches.length == 1 && matches.first.group(0) == key) {
          String extractedKey = matches.first.group(1) ?? ''; // e.g., 'name'
          var value = _getValueByKey(
            key: extractedKey,
            data: data,
            extraArgs: extraArgs,
            context: context,
          );
          if (canReturnNull == true) {
            return value;
          }
          return value ?? key;
        }
        String parsedString = key;
        for (RegExpMatch match in matches) {
          String placeholder = match.group(0) ?? ''; // e.g., '${name}'
          String extractedKey = match.group(1) ?? ''; // e.g., 'name'
          var value = _getValueByKey(
            key: extractedKey,
            data: data,
            extraArgs: extraArgs,
            context: context,
          );
          parsedString = parsedString.replaceFirst(
              placeholder, value == null ? "" : value.toString());
        }
        return parsedString;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static dynamic _getValueByKey({
    required String? key,
    required Map? data,
    required Map? extraArgs,
    required BuildContext context,
  }) {
    if (data != null && key != null) {
      if (key.startsWith("global")) {
        List<String> separatedKeys = _separateKey(key);
        if (separatedKeys[1] == 'user') {
          Map user =
              context.read<IUserRepository>().user ?? {};
          dynamic value = user[separatedKeys[2]];
          // Nested paths, e.g. ${global.user.MY_PRIVILEGES.ORG.inventory.access}.
          if (separatedKeys.length > 3) {
            return _resolveKey(keys: separatedKeys.sublist(3), data: value);
          }
          return value;
        } else {
          AppBloc appBloc = context.read<AppBloc>();
          dynamic value = appBloc.state.globalData[separatedKeys[1]];
          // Nested paths, e.g. ${global.access.ORG.inventory.access}.
          if (separatedKeys.length > 2) {
            return _resolveKey(keys: separatedKeys.sublist(2), data: value);
          }
          return value;
        }
      }
      if (key.startsWith("storage")) {
        List<String> separatedKeys = _separateKey(key);
        StorageRepository storageRepository = context.read<StorageRepository>();
        return storageRepository.readSync(key: separatedKeys[1]);
      }
      if (key.startsWith("root")) {
        if (key == 'root') {
          return data;
        }
        key = key.substring(5);
      } else if ((extraArgs?['keys'] as List? ?? []).isNotEmpty) {
        List<String> keyList = (extraArgs!['keys'] as List).cast<String>();
        String combinedKey = '';
        for (String subKey in keyList) {
          combinedKey =
              '$combinedKey${_placeholderPattern.firstMatch(subKey)?.group(1)}.';
        }
        key = combinedKey + key;
      }
      List<String> separatedKeys = _separateKey(key);
      return _resolveKey(keys: separatedKeys, data: data);
    }
    return null;
  }

  static dynamic _resolveKey({
    required List<String> keys,
    required dynamic data,
  }) {
    try {
      String key = keys.removeAt(0);
      if (key == 'this') {
        return data;
      } else if (key == 'length') {
        return (data as List? ?? []).length;
      } else if (data is Map) {
        data = data[key];
      } else if (data is List) {
        data = data[int.tryParse(key)!];
      }
      if (keys.isNotEmpty) {
        return _resolveKey(keys: keys, data: data);
      }
      return data;
    } catch (_) {
      rethrow;
    }
  }

  static void updateGlobalValue({
    required String keyPath,
    required dynamic value,
    required BuildContext context,
  }) {
    if (!keyPath.startsWith('global.')) {
      return;
    }
    keyPath = keyPath.substring('global.'.length);
    if (keyPath.isEmpty) {
      return;
    }

    AppBloc appBloc = context.read<AppBloc>();
    Map globalData = appBloc.state.globalData;
    IUserRepository? userRepository = context.read<IUserRepository?>();

    if (keyPath == 'user' || keyPath.startsWith('user.')) {
      Map user = Map.from(userRepository?.user ?? globalData['user'] ?? {});
      final String userKeyPath =
          keyPath == 'user' ? '' : keyPath.substring('user.'.length);
      if (userKeyPath.isNotEmpty) {
        updateValue(
          key: '\${$userKeyPath}',
          value: value,
          data: user,
          extraArgs: {},
        );
      }
      if (userRepository != null) {
        userRepository.user = user;
      }
      context.read<AppBloc>().state.globalData['user'] = user;
      return;
    }

    updateValue(
      key: '\${$keyPath}',
      value: value,
      data: globalData,
      extraArgs: {},
    );
  }

  static void updateValue({
    required String? key,
    required dynamic value,
    required Map? data,
    required Map? extraArgs,
    BuildContext? context,
  }) {
    try {
      if (data != null && key != null) {
        Iterable<RegExpMatch> matches = _placeholderPattern.allMatches(key);
        if (matches.length == 1 && matches.first.group(0) == key) {
          String extractedKey = matches.first.group(1) ?? ''; // e.g., 'name'
          if ((extraArgs?['keys'] as List? ?? []).isNotEmpty && extractedKey.startsWith('root.') == false) {
            List<String> keyList = (extraArgs!['keys'] as List).cast<String>();
            String combinedKey = '';
            for (String subKey in keyList) {
              combinedKey =
                  '$combinedKey${_placeholderPattern.firstMatch(subKey)?.group(1)}.';
            }
            extractedKey = combinedKey + extractedKey;
          }
          if (extractedKey.startsWith('global.') && context != null) {
            updateGlobalValue(
              keyPath: extractedKey,
              value: value,
              context: context,
            );
            print(context.read<AppBloc>().state.globalData);
            return;
          }
          if (extractedKey.startsWith('root.') == true) {
            extractedKey = extractedKey.substring(5);
          }
          List<String> separatedKeys = _separateKey(extractedKey);
          _updateKey(keys: separatedKeys, value: value, data: data);
        }
      }
    } catch (_) {
      rethrow;
    }
  }

  static dynamic _updateKey({
    required List<String> keys,
    required dynamic value,
    required dynamic data,
  }) {
    try {
      if (keys.isEmpty) return data;
      if (keys.length == 1) {
        String lastKey = keys.removeAt(0);
        if (data is Map) {
          data[lastKey] = value;
        } else if (data is List) {
          int? index = int.tryParse(lastKey);
          if (index != null && index >= 0 && index < data.length) {
            data[index] = value;
          }
        }
        return data;
      } else {
        String currentKey = keys.removeAt(0);
        if (data is Map) {
          if (data[currentKey] == null ||
              (data[currentKey] is! Map && data[currentKey] is! List)) {
            data[currentKey] = <dynamic, dynamic>{};
          } else if (data[currentKey] is Map &&
              data[currentKey] is! Map<dynamic, dynamic>) {
            try {
              data[currentKey] = Map<dynamic, dynamic>.from(data[currentKey]);
            } catch (_) {}
          }
          data = data[currentKey];
        } else if (data is List) {
          int? index = int.tryParse(currentKey);
          if (index != null && index >= 0 && index < data.length) {
            if (data[index] == null ||
                (data[index] is! Map && data[index] is! List)) {
              data[index] = <dynamic, dynamic>{};
            }
            data = data[index];
          } else {
            return data;
          }
        } else {
          return data;
        }
      }
      if (keys.isNotEmpty) {
        return _updateKey(keys: keys, value: value, data: data);
      }
      return data;
    } catch (_) {
      rethrow;
    }
  }

  static String combineKeys(
    String key,
    Map? extraArgs, [
    bool templateForm = false,
  ]) {
    if (extraArgs?['keys'] == null) {
      return key;
    }
    List<String> keys = (extraArgs?['keys'] as List)
        .map((e) => _placeholderPattern.firstMatch(e)?.group(1))
        .whereType<String>()
        .toList();
    keys.add(key);
    String combinedKey = keys[0];
    for (int i = 1; i < keys.length; i++) {
      if (keys[i].startsWith('[')) {
        combinedKey += keys[i];
      } else {
        combinedKey += '.${keys[i]}';
      }
    }
    if (templateForm) {
      return '\${$combinedKey}';
    }
    return combinedKey;
  }

  static List<String> _separateKey(String key) {
    RegExp separatorPattern = RegExp(r'[\.\[]|\]');
    List<String> separatedKeys = key.split(separatorPattern);
    separatedKeys.removeWhere((key) => key.isEmpty);
    return separatedKeys;
  }

  static Map updateWidgetArgs(
    Map? widgetArgs,
    List<String> keys, {
    bool resetKeys = false,
  }) {
    Map newWidgetArgs = Map.from(widgetArgs ?? {});
    if (newWidgetArgs['keys'] == null || resetKeys) {
      newWidgetArgs['keys'] = [];
    }
    List updatedKeys = (newWidgetArgs['keys'] as List).toList();
    for (String key in keys) {
      String wrappedKey = key.startsWith("\$") ? key : '\${$key}';
      // A `${root.X}` key (e.g. a listView whose listKey is `${root.GALLERY}`) starts the path again
      // from the page data: drop the outer scope and keep `X`, so a row's `${NAME}` reads `X.[i].NAME`
      // and not `root.X.[i].NAME` (which resolved to null), also inside a sheet opened from another row.
      final String? innerKey = _placeholderPattern.firstMatch(wrappedKey)?.group(1);
      if (innerKey != null &&
          innerKey.startsWith('root.') &&
          wrappedKey == '\${$innerKey}') {
        updatedKeys = [];
        wrappedKey = '\${${innerKey.substring(5)}}';
      }
      updatedKeys.add(wrappedKey);
    }
    newWidgetArgs['keys'] = updatedKeys;
    return newWidgetArgs;
  }

  static dynamic resolveValue({
    required dynamic value,
    required Map? data,
    required Map? extraArgs,
    required BuildContext context,
    bool canReturnNull = true,
  }) {
    try {
      var resolvedValue = _resolveValue(
          value: value,
          data: data,
          extraArgs: extraArgs,
          context: context,
          canReturnNull: canReturnNull);
      if (canReturnNull == true) {
        return resolvedValue;
      }
      return resolvedValue ?? value;
    } catch (_) {
      return null;
    }
  }

  static dynamic _resolveValue({
    required dynamic value,
    required Map? data,
    required Map? extraArgs,
    required BuildContext context,
    bool canReturnNull = true,
  }) {
    try {
      if (value is String) {
        return getValue(
          key: value,
          data: data,
          extraArgs: extraArgs,
          context: context,
          canReturnNull: canReturnNull,
        );
      }
      if (value is List) {
        List resolvedValue = [];
        for (var element in value) {
          var resolvedElement = _resolveValue(
            value: element,
            data: data,
            extraArgs: extraArgs,
            context: context,
            canReturnNull: canReturnNull,
          );
          resolvedValue.add(resolvedElement);
        }
        return resolvedValue;
      }
      if (value is Map) {
        Map resolvedValue = {};
        for (var entry in value.entries) {
          resolvedValue[entry.key] = _resolveValue(
            value: entry.value,
            data: data,
            extraArgs: extraArgs,
            context: context,
            canReturnNull: canReturnNull,
          );
        }
        return resolvedValue;
      }
      return value;
    } catch (_) {
      return null;
    }
  }
}
