import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/FontWeight.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:readmore/readmore.dart';

class MiText extends MiStatelessWidget {
  final Param<String, String>? text;
  final Param<double, num>? size;
  final Param<FontWeight, int>? weight;
  final Param<int, int>? maxLines;
  final Param<bool, bool>? collapsible;
  final Param<String, String>? fontFamily;

  const MiText({
    super.key,
    super.cubit,
    super.widgetArgs,
    super.color,
    super.width,
    super.padding,
    super.margin,
    super.alignment,
    super.height,
    this.text,
    this.size,
    this.weight,
    this.maxLines,
    this.collapsible,
    this.fontFamily,
  });

  MiText.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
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
  })  : text = Param(text),
        size = Param(size, DoubleHelper.get),
        weight = Param(weight, FontWeightHelper.get),
        maxLines = Param(maxLines),
        collapsible = Param(collapsible),
        fontFamily = Param(fontFamily),
        super(
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    if (text == null || resolveParamToString(text) == null) {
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
      );
    } else {
      style = TextStyle(
        fontSize: resolveParam(size) ?? 16,
        color: resolveParam(color) ?? resolveColor('t1'),
        fontWeight: resolveParam(weight),
      );
    }
    String resolvedText = resolveParamToString(text) ?? text?.value ?? '';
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
