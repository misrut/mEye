import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/WidgetHelperDeprecated.dart';
import 'package:misrut_core/src/theme/theme.dart';

class ChatMessageCardHelper {
  static String? cardColor(bool active) {
    if (active) {
      return 'white';
    } else {
      return 'disabled';
    }
  }

  static String? onCardColor(bool active) {
    if (active) {
      return 'primary';
    } else {
      return 'disabled';
    }
  }

  static List<BoxShadow>? get cardShadow {
    // return [];
    return CustomTheme.shadow100;
  }

  static bool get hasBorder {
    return false;
  }

  static Border? cardBorder({
    required bool hasBorder,
    required bool active,
    required MiCubit cubit,
  }) {
    if (!hasBorder) {
      return Border.all(
        strokeAlign: BorderSide.strokeAlignOutside,
        color: active
            ? WidgetHelperDeprecated.resolveColor(
                    color: 'neutral95', cubit: cubit) ??
                Colors.black
            : WidgetHelperDeprecated.resolveColor(
                    color: 'neutral90', cubit: cubit) ??
                Colors.black,
        width: 1,
      );
    }
    return Border.all(
      strokeAlign: BorderSide.strokeAlignInside,
      color: active
          ? WidgetHelperDeprecated.resolveColor(
                  color: 'secondaryContainer', cubit: cubit) ??
              Colors.black
          : WidgetHelperDeprecated.resolveColor(color: 't3', cubit: cubit) ??
              Colors.black,
      width: 1,
    );
  }

  static EdgeInsets? get cardPadding {
    return const EdgeInsets.all(12);
  }

  static Alignment? get cardAlignment {
    return Alignment.centerLeft;
  }
}
