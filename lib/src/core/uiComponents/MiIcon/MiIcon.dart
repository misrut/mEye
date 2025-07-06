import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/IconDataHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

class MiIcon extends MiStatelessWidget {
  final Param<dynamic, String> icon =
      const Param('icon', helper: IconDataHelper.get);
  final Param<double, num> size = const Param('size', helper: DoubleHelper.get);

  static const String componentName = 'icon';
  @override
  String get getComponentName => componentName;

  const MiIcon({
    super.key,
    required super.componentConfig,
  });

  const MiIcon.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiIcon.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? icon,
    num? size,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              "color": color,
              "width": width,
              "height": height,
              "padding": padding,
              "margin": margin,
              "alignment": alignment,
              "icon": icon,
              "size": size,
            },
          ),
        );

  String? getIconString(String? icon) {
    if (cubit == null || icon == null) return null;
    if (icon.startsWith('<svg')) return icon;
    return IconDataHelper.getIconSvg(cubit: cubit!, icon: icon);
  }

  @override
  Widget? buildWidget(BuildContext context) {
    var resolvedIcon = resolveParam(icon) ?? getRawValue(icon);
    var resolvedColor = resolveParam(color);
    if (resolvedIcon is IconData) {
      return Icon(
        resolvedIcon,
        size: resolveParam(size),
        color: resolvedColor,
      );
    }
    String? svgIcon = getIconString(resolvedIcon);
    if (svgIcon != null) {
      return SvgPicture.string(
        svgIcon,
        colorFilter: resolvedColor != null
            ? ColorFilter.mode(resolvedColor, BlendMode.srcIn)
            : null,
        width: resolveParam(size),
        height: resolveParam(size),
        alignment: Alignment.center,
      );
    }
    return null;
  }
}
