import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/FontWeight.dart';
import 'package:meye/src/core/helpers/TextDecorationHelper.dart';
import 'package:meye/src/core/helpers/TextHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:readmore/readmore.dart';

class MiText extends MiStatelessWidget {
  final Param<String, String> text = const Param('text');
  final Param<double, num> size =
      const Param('size', helper: DoubleHelper.get, defaultValue: 16);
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
  final Param<TextDecoration, dynamic> decoration =
      const Param('decoration', helper: TextDecorationHelper.get);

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
    dynamic textDecoration,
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
              "decoration": textDecoration,
            },
          ),
        );

  @override
  Widget buildWidget(BuildContext context) {
    TextStyle textStyle;
    if (resolveParamToString(text) == null) {
      return const SizedBox.shrink();
    }
    var resolvedStyle = resolveParam(style);
    double? resolvedFontSize = resolveParam(
      size,
      priorityDefaultValue:
          TextHelper.getSizeFromStyle(resolvedStyle, componentConfig.cubit),
    );
    FontWeight? resolvedWeight = resolveParam(
      weight,
      priorityDefaultValue:
          TextHelper.getWeightFromStyle(resolvedStyle, componentConfig.cubit),
    );
    String? resolvedFontFamily = resolveParam(
      fontFamily,
      priorityDefaultValue: TextHelper.getFontFamilyFromStyle(
          resolvedStyle, componentConfig.cubit),
    );
    String? resolvedLocalFontFamily = resolveParam(
      localFontFamily,
      priorityDefaultValue: TextHelper.getLocalFontFamilyFromStyle(
          resolvedStyle, componentConfig.cubit),
    );
    double? resolvedLineHeight = resolveParam(
      lineHeight,
      priorityDefaultValue: TextHelper.getLineHeightFromStyle(
          resolvedStyle, componentConfig.cubit),
    );
    double? resolvedLetterSpacing = resolveParam(
      letterSpacing,
      priorityDefaultValue: TextHelper.getLetterSpacingFromStyle(
          resolvedStyle, componentConfig.cubit),
    );
    String? resolvedCasing = resolveParam(casing,
        priorityDefaultValue: TextHelper.getCasingFromStyle(
            resolvedStyle, componentConfig.cubit));
    TextDecoration? resolvedDecoration = resolveParam(
      decoration,
      priorityDefaultValue: TextHelper.getDecorationFromStyle(
          resolvedStyle, componentConfig.cubit),
    );
    if (resolvedLocalFontFamily == 'Manrope') {
      resolvedLetterSpacing = 0.8;
    }
    if (resolvedFontFamily != null) {
      textStyle = GoogleFonts.getFont(
        resolvedFontFamily,
        fontSize: resolvedFontSize ?? 16,
        color: resolveParam(color) ?? resolveColor('t1'),
        fontWeight: resolvedWeight,
        height: resolvedLineHeight,
        letterSpacing: resolvedLetterSpacing,
        decoration: resolvedDecoration,
      );
    } else {
      textStyle = TextStyle(
        fontSize: resolvedFontSize,
        color: resolveParam(color) ?? resolveColor('t1'),
        fontWeight: resolvedWeight,
        fontFamily: resolvedLocalFontFamily,
        height: resolvedLineHeight,
        letterSpacing: resolvedLetterSpacing,
        decoration: resolvedDecoration,
      );
    }
    String resolvedText = resolveParamToString(text) ?? '';
    if (resolvedCasing != null) {
      if (resolvedCasing == 'uppercase') {
        resolvedText = resolvedText.toUpperCase();
      } else if (resolvedCasing == 'lowercase') {
        resolvedText = resolvedText.toLowerCase();
      } else if (resolvedCasing == 'normal') {
        resolvedText = resolvedText;
      }
    }
    int? resolvedMaxLines = resolveParam(maxLines);
    return (!(resolveParam(collapsible) ?? false))
        ? Text(
            resolvedText,
            style: textStyle,
            maxLines: resolvedMaxLines,
            overflow: TextOverflow.ellipsis,
          )
        : ReadMoreText(
            resolvedText,
            trimLines: resolvedMaxLines ?? 1,
            colorClickableText: resolveColor('accent'),
            trimMode: TrimMode.Line,
            trimCollapsedText: 'show more',
            trimExpandedText: ' show less',
            style: textStyle,
          );
  }
}
