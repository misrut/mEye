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
  final Param<double, num> lineHeight =
      const Param('lineHeight', helper: DoubleHelper.get);
  final Param<double, num> letterSpacing =
      const Param('letterSpacing', helper: DoubleHelper.get);
  final Param<String, String> style = const Param('style');
  final Param<String, String> casing = const Param('casing');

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
    String? style,
    String? casing,
    num? letterSpacing,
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
              "style": style,
              "casing": casing,
              "letterSpacing": letterSpacing,
            },
          ),
        );

  @override
  Widget buildWidget(BuildContext context) {
    Map<String, dynamic>? baseStyleProperties =
        cubit?.themeRepository.themeData['textStyles'];
    TextStyle textStyle;
    if (resolveParamToString(text) == null) {
      return const SizedBox.shrink();
    }
    var resolvedStyle = resolveParam(style);
    if (resolvedStyle != null &&
        baseStyleProperties != null &&
        baseStyleProperties.containsKey(resolvedStyle)) {
      baseStyleProperties = baseStyleProperties[resolvedStyle];
    }
    double? resolvedFontSize = resolveParam(
      size,
      priorityDefaultValue:
          (baseStyleProperties?['fontSize'] as num?)?.toDouble(),
    );
    FontWeight? resolvedWeight = resolveParam(
      weight,
      priorityDefaultValue: baseStyleProperties?['fontWeight'] as int?,
    );
    String? resolvedFontFamily = resolveParam(
      fontFamily,
      priorityDefaultValue: (baseStyleProperties?['fontFamily'] as String?),
    );
    String? resolvedLocalFontFamily = resolveParam(
      localFontFamily,
      priorityDefaultValue:
          (baseStyleProperties?['localFontFamily'] as String?),
    );
    double? resolvedLineHeight = resolveParam(
      lineHeight,
      priorityDefaultValue:
          (baseStyleProperties?['lineHeight'] as num?)?.toDouble(),
    );
    double? resolvedLetterSpacing = resolveParam(
      letterSpacing,
      priorityDefaultValue:
          (baseStyleProperties?['letterSpacing'] as num?)?.toDouble(),
    );
    if (resolvedFontFamily != null) {
      textStyle = GoogleFonts.getFont(
        resolvedFontFamily,
        fontSize: resolvedFontSize ?? 16,
        color: resolveParam(color) ?? resolveColor('t1'),
        fontWeight: resolvedWeight,
        height: resolvedLineHeight,
        letterSpacing: resolvedLetterSpacing,
      );
    } else {
      textStyle = TextStyle(
        fontSize: resolvedFontSize ?? 16,
        color: resolveParam(color) ?? resolveColor('t1'),
        fontWeight: resolvedWeight,
        fontFamily: resolvedLocalFontFamily,
        height: resolvedLineHeight,
        letterSpacing: resolvedLetterSpacing,
      );
    }
    String resolvedText = resolveParamToString(text) ?? '';
    String? resolvedCasing = resolveParam(casing);
    if (resolvedCasing != null) {
      if (resolvedCasing == 'uppercase') {
        resolvedText = resolvedText.toUpperCase();
      } else if (resolvedCasing == 'lowercase') {
        resolvedText = resolvedText.toLowerCase();
      }
    }
    return (!(resolveParam(collapsible) ?? false))
        ? Text(
            resolvedText,
            style: textStyle,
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
            style: textStyle,
          );
  }
}
