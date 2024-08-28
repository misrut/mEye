import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/theme/theme.dart';

class BaseMessageCard extends MiStatelessWidget {
  final dynamic data;
  final Param? action;
  final BoxConstraints constraints;
  final bool active;

  const BaseMessageCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.data,
    required this.action,
    required this.constraints,
    required this.active,
  });

  Color? get cardColor {
    if (active) {
      return resolveColor('white');
    } else {
      return resolveColor('disabled');
    }
  }

  Color? get onCardColor {
    if (active) {
      return resolveColor('primary');
    } else {
      return resolveColor('disabled');
    }
  }

  List<BoxShadow>? get cardShadow {
    // return [];
    return CustomTheme.shadow100;
  }

  bool get hasBorder {
    return false;
  }

  Border? get cardBorder {
    if (!hasBorder) {
      return Border.all(
      strokeAlign: BorderSide.strokeAlignInside,
      color: active
          ? resolveColor('neutral95') ?? Colors.black
          : resolveColor('neutral90') ?? Colors.black,
      width: 1,
    );
    }
    return Border.all(
      strokeAlign: BorderSide.strokeAlignInside,
      color: active
          ? resolveColor('secondaryContainer') ?? Colors.black
          : resolveColor('t3') ?? Colors.black,
      width: 1,
    );
  }

  double? get cardWidth {
    return constraints.maxWidth;
  }

  EdgeInsets? get cardPadding {
    return const EdgeInsets.all(12);
  }

  Alignment? get cardAlignment {
    return Alignment.centerLeft;
  }

  @override
  Widget? buildWidget(BuildContext context) {
    return GestureDetector(
      onTap: !active
          ? null
          : () {
              if (data == null) {
                cubit?.invokeAction(
                  action: resolveParam(action),
                  widgetArgs: {},
                );
              } else {
                cubit?.invokeAction(
                  action: resolveParam(action),
                  widgetArgs: widgetArgs,
                );
              }
            },
      child: Container(
        width: cardWidth,
        padding: cardPadding,
        alignment: cardAlignment,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: cardBorder,
          boxShadow: cardShadow,
        ),
        child: buildCardBody(context),
      ),
    );
  }

  Widget? buildCardBody(BuildContext context) {
    return null;
  }
}
