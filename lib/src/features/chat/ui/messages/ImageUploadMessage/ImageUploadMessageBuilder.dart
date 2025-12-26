import 'package:flutter/material.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'ImageUploadMessage.dart';

class ImageUploadMessageBuilder implements IMiWidgetBuilder {
  static const componentName = 'imageUploadMessage';
  static const componentTypeName = 'imageUpload';

  const ImageUploadMessageBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return ImageUploadMessage(
      cubit: cubit,
      widgetArgs: widgetArgs,
      color: ParamDeprecated.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: ParamDeprecated.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: ParamDeprecated.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: ParamDeprecated.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: ParamDeprecated.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          ParamDeprecated.nullable<double, num>(component['height'], DoubleHelper.get),
      data: ParamDeprecated.nullable<dynamic, String>(component['data']),
      action: ParamDeprecated.nullable(component['action']),
      active: component['active'],
      imagePath: ParamDeprecated.nullable(component['imagePath']),
      folderPath: ParamDeprecated.nullable(component['folderPath']),
      public: ParamDeprecated.nullable(component['public']),
      allowMultiple: ParamDeprecated.nullable(component['allowMultiple']),
      maxImages: ParamDeprecated.nullable(component['maxImages']),
      signedUrlApi: ParamDeprecated.nullable(component['signedUrlApi']),
      label: ParamDeprecated.nullable(component['label']),
      description: ParamDeprecated.nullable(component['description']),
      imageTaggingKey: ParamDeprecated.nullable(component['imageTaggingKey']),
      imageTaggingLabel: ParamDeprecated.nullable(component['imageTaggingLabel']),
      imageTaggingTextFieldLabel:
          ParamDeprecated.nullable(component['imageTaggingTextFieldLabel']),
      localPreview: ParamDeprecated.nullable(component['localPreview']),
      maxUploadSize:
          ParamDeprecated.nullable(component['maxUploadSize'], DoubleHelper.get),
      allowedExtensions: ParamDeprecated.nullable(component['allowedExtensions']),
    );
  }
}
