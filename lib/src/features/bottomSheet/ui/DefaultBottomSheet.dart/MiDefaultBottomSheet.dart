import 'package:flutter/material.dart';
import 'package:meye/src/core/helpers/AlignmentHelper.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheet.dart';

class MiDefaultBottomSheet extends IMiBottomSheet {
  /// When true the sheet content is wrapped in a [Form] (cubit.formKeySheet), so `validateForm` with
  /// `"target": "sheet"` runs the fields' validation (isRequired, validationRegex) inside the sheet.
  final bool form;

  const MiDefaultBottomSheet({
    this.form = false,
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.childComponent,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
  });

  MiDefaultBottomSheet.internal({
    this.form = false,
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map? childComponent,
  }) : super(
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          childComponent: ParamDeprecated(childComponent),
        );

  @override
  Widget buildWidget(BuildContext context) {
    final Widget content =
        cubit?.miFactory.build(childComponent?.value, cubit!, widgetArgs) ??
            const SizedBox.shrink();
    if (!form) return content;
    return Form(key: cubit?.formKeySheet, child: content);
  }
}
