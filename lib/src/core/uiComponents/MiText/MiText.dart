import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/FontWeight.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:readmore/readmore.dart';

class MiText extends MiStatelessWidget {
  final Param<String, String> text = const Param('text');
  final Param<double, num> size = const Param('size', helper: DoubleHelper.get);
  final Param<FontWeight, int> weight =
      const Param('weight', helper: FontWeightHelper.get);
  final Param<int, int> maxLines = const Param('maxLines');
  final Param<bool, bool> collapsible = const Param('collapsible');
  final Param<String, String> fontFamily = const Param('fontFamily');
  final Param<String, String> localFontFamily = const Param('localFontFamily');
  final Param<double, num> lineHeight = const Param('lineHeight', helper: DoubleHelper.get);

  static const String componentName = 'text';
  @override
  String get getComponentName => componentName;

  const MiText({
    super.key,
    required super.componentConfig,
  });

  const MiText.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiText.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? text,
    num? size,
    int? weight,
    int? maxLines,
    bool? collapsible,
    String? fontFamily,
    String? localFontFamily,
    num? lineHeight,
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
              "text": text,
              "size": size,
              "weight": weight,
              "maxLines": maxLines,
              "collapsible": collapsible,
              "fontFamily": fontFamily,
              "localFontFamily": localFontFamily,
              "lineHeight": lineHeight,
            },
          ),
        );

  @override
  Widget buildWidget(BuildContext context) {
    if (resolveParamToString(text) == null) {
      return const SizedBox.shrink();
    }
    TextStyle style;
    var fontFamily = resolveParam(this.fontFamily);
    if (fontFamily != null) {
      style = GoogleFonts.getFont(
        fontFamily,
        fontSize: resolveParam(size) ?? 16,
        color: resolveParam(color) ?? resolveColor('t1'),
        fontWeight: resolveParam(weight),
        height: resolveParam(lineHeight),
      );
    } else {
      style = TextStyle(
        fontSize: resolveParam(size) ?? 16,
        color: resolveParam(color) ?? resolveColor('t1'),
        fontWeight: resolveParam(weight),
        fontFamily: resolveParam(localFontFamily),
        height: resolveParam(lineHeight),
      );
    }
    String resolvedText = resolveParamToString(text) ?? '';
    return (!(resolveParam(collapsible) ?? false))
        ? Text(
            resolvedText,
            style: style,
            maxLines: resolveParam(maxLines),
            overflow: TextOverflow.ellipsis,
          )
        : ReadMoreText(
            resolvedText,
            trimLines: resolveParam(maxLines) ?? 1,
            colorClickableText: resolveColor('accent'),
            trimMode: TrimMode.Line,
            trimCollapsedText: 'show more',
            trimExpandedText: ' show less',
            style: style,
          );
  }
}
