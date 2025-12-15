import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';

class MiSearchField extends MiStatelessWidget {
  final Param<String, String> label = const Param('label');
  final Param<String, String> labelBehavior =
      const Param('labelBehavior'); // hide, separate, inline
  final Param<double, num> fontSize = const Param('fontSize');
  // final Param<String, String>? value;
  // final Param<TextInputType, String>? valueType;
  final Param<Color, String> fillColor = const Param('fillColor');
  final Param<double, num> borderRadius = const Param('borderRadius');
  final Param<Color, String> borderColor = const Param('borderColor');
  final Param<Color, String> focusBorderColor = const Param('focusBorderColor');
  // final Param<bool, bool>? isRequired;
  // final Param<String, String>? validationRegex;
  // final Param<String, String>? validationMessage;
  // final String? Function(String?)? validator;
  // final void Function(String?)? onChanged;
  // final TextEditingController? controller;
  // final FocusNode? focusNode;
  final Param<String, String> listKey = const Param('listKey');
  final Param<List, List> props = const Param('props');
  final Param<String, String> nestedListKey = const Param('nestedListKey');
  final Param<List, List> nestedProps = const Param('nestedProps');
  final Param<EdgeInsets, List> contentPadding =
      const Param('contentPadding', helper: EdgeInsetsHelper.get);

  static const String componentName = 'searchField';
  @override
  String get getComponentName => componentName;

  const MiSearchField({super.key, required super.componentConfig});

  const MiSearchField.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiSearchField.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? label,
    String? labelBehavior,
    num? fontSize,
    String? fillColor,
    num? borderRadius,
    String? borderColor,
    String? focusBorderColor,
    String? listKey,
    List? props,
    String? nestedListKey,
    List? nestedProps,
    List? contentPadding,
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
            "label": label,
            "labelBehavior": labelBehavior,
            "fontSize": fontSize,
            "fillColor": fillColor,
            "borderRadius": borderRadius,
            "borderColor": borderColor,
            "focusBorderColor": focusBorderColor,
            "listKey": listKey,
            "props": props,
            "nestedListKey": nestedListKey,
            "nestedProps": nestedProps,
            "contentPadding": contentPadding,
          },
        ));

  @override
  Widget buildWidget(BuildContext context) {
    return MiTextFormField.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      padding: getRawValue(padding),
      margin: getRawValue(margin),
      alignment: getRawValue(alignment),
      color: getRawValue(color),
      width: getRawValue(width),
      height: getRawValue(height),
      label: getRawValue(label) ?? 'Search',
      labelBehavior: getRawValue(labelBehavior),
      fontSize: getRawValue(fontSize),
      value: null,
      valueType: null,
      fillColor: getRawValue(fillColor),
      borderRadius: getRawValue(borderRadius),
      borderColor: getRawValue(borderColor),
      validationRegex: null,
      validationMessage: null,
      isRequired: null,
      onChanged: (newValue) {
        // TODO: figure out if this is okay
        cubit?.searchInList(
          searchTerm: newValue != '' ? newValue : null,
          listKey: getRawValue(listKey),
          props: resolveParam(props),
          nestedListKey: getRawValue(nestedListKey),
          nestedProps: resolveParam(nestedProps),
          widgetArgs: widgetArgs,
        );
      },
      contentPadding: getRawValue(contentPadding),
    );
  }
}
