import 'dart:convert';

/// Typed accessors for `menuOption.getByItemId` payloads (`OPTION_GROUPS`, `COMBINATIONS`).
///
/// Field types follow the live API:
/// - `IS_REQUIRED`: bool
/// - `MIN_SELECT` / `MAX_SELECT` / ids / display orders: num (int in JSON)
/// - `GROUP_TYPE`: String (`"Variant"` | `"Addon"`, any casing)
/// - `GROUP_STATUS` / `OPTION_STATUS`: String (`"Active"` | `"Inactive"`)
/// - `OPTION_PRICE`: num
/// - `COMBINATIONS[].OPTION_IDS`: List<int> or JSON-encoded string (documented variant)
class OptionsSheetDataUtil {
  const OptionsSheetDataUtil._();

  static bool readBool(dynamic value) => value is bool ? value : false;

  static int readInt(dynamic value, {required int defaultValue}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return defaultValue;
  }

  static double readDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return 0;
  }

  static String readString(dynamic value) => value is String ? value : '';

  static int? readId(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  /// API sends `"Active"` or `"Inactive"`. A missing status is treated as active.
  static bool isActiveStatus(dynamic value) {
    if (value is String) return value == 'Active';
    return true;
  }

  static List<Map> readOptionGroups(Map optionData) {
    final raw = optionData['OPTION_GROUPS'];
    if (raw is! List) return const [];
    return raw.whereType<Map>().toList();
  }

  static List<Map> readCombinations(Map optionData) {
    final raw = optionData['COMBINATIONS'];
    if (raw is! List) return const [];
    return raw.whereType<Map>().toList();
  }

  static String groupType(Map group) => readString(group['GROUP_TYPE']).toLowerCase();

  static bool isVariantGroup(Map group) => groupType(group) == 'variant';

  static bool isAddonGroup(Map group) => groupType(group) == 'addon';

  static int minSelect(Map group) => readInt(group['MIN_SELECT'], defaultValue: 0);

  static int maxSelect(Map group) => readInt(group['MAX_SELECT'], defaultValue: 1);

  static bool isRequiredGroup(Map group) => readBool(group['IS_REQUIRED']);

  /// Minimum selections the user must make in this group.
  static int effectiveMinSelect(Map group) {
    final min = minSelect(group);
    if (min > 0) return min;
    if (isRequiredGroup(group)) return 1;
    return 0;
  }

  static bool groupRequiresSelection(Map group) => effectiveMinSelect(group) > 0;

  static bool isSelectionSatisfied(Map group, int selectedCount) {
    return selectedCount >= effectiveMinSelect(group);
  }

  static int groupDisplayOrder(Map group) {
    if (group['DISPLAY_ORDER'] != null) {
      return readInt(group['DISPLAY_ORDER'], defaultValue: 0);
    }
    return readInt(group['GROUP_DISPLAY_ORDER'], defaultValue: 0);
  }

  static int optionDisplayOrder(Map option) =>
      readInt(option['OPTION_DISPLAY_ORDER'], defaultValue: 0);

  static bool isSingleSelectGroup(Map group) {
    if (isVariantGroup(group)) return true;
    return maxSelect(group) <= 1;
  }

  static bool contributesToVariantPricing(Map group) {
    if (isAddonGroup(group)) return false;
    if (isVariantGroup(group)) return true;
    return isSingleSelectGroup(group);
  }

  static List<Map> activeGroups(List<Map> optionGroups) {
    final groups = optionGroups
        .where((group) => isActiveStatus(group['GROUP_STATUS']))
        .toList();
    groups.sort(
      (a, b) => groupDisplayOrder(a).compareTo(groupDisplayOrder(b)),
    );
    return groups;
  }

  static List<Map> activeOptions(Map group) {
    final raw = group['OPTIONS'];
    if (raw is! List) return const [];
    final options = raw
        .whereType<Map>()
        .where((option) => isActiveStatus(option['OPTION_STATUS']))
        .toList();
    options.sort(
      (a, b) =>
          optionDisplayOrder(a).compareTo(optionDisplayOrder(b)),
    );
    return options;
  }

  static List<int> combinationOptionIds(dynamic rawValue) {
    if (rawValue is List) {
      return rawValue.map(readId).whereType<int>().toList()..sort();
    }
    if (rawValue is String && rawValue.isNotEmpty) {
      try {
        return combinationOptionIds(jsonDecode(rawValue));
      } catch (_) {
        return const [];
      }
    }
    return const [];
  }

  static List<int> applyOptionTap({
    required Map group,
    required int optionId,
    required List<int> selected,
  }) {
    final next = [...selected];
    final max = maxSelect(group);

    if (isSingleSelectGroup(group)) {
      return [optionId];
    }
    if (next.contains(optionId)) {
      next.remove(optionId);
    } else if (max <= 0 || next.length < max) {
      next.add(optionId);
    }
    return next;
  }
}
