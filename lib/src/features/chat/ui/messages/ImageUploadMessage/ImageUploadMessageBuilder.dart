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
      color: Param.nullable<Color, String>(
          component['color'], cubit.themeRepository.helper.get),
      width: Param.nullable<double, num>(component['width'], DoubleHelper.get),
      padding: Param.nullable<EdgeInsets, List>(
          component['padding'], EdgeInsetsHelper.get),
      margin: Param.nullable<EdgeInsets, List>(
          component['margin'], EdgeInsetsHelper.get),
      alignment: Param.nullable<Alignment, String>(
          component['alignment'], AlignmentHelper.get),
      height:
          Param.nullable<double, num>(component['height'], DoubleHelper.get),
      data: Param.nullable<dynamic, String>(component['data']),
      action: Param.nullable(component['action']),
      active: component['active'],
      imagePath: Param.nullable(component['imagePath']),
      folderPath: Param.nullable(component['folderPath']),
      public: Param.nullable(component['public']),
      allowMultiple: Param.nullable(component['allowMultiple']),
      maxImages: Param.nullable(component['maxImages']),
      signedUrlApi: Param.nullable(component['signedUrlApi']),
      label: Param.nullable(component['label']),
      description: Param.nullable(component['description']),
      imageTaggingKey: Param.nullable(component['imageTaggingKey']),
      imageTaggingLabel: Param.nullable(component['imageTaggingLabel']),
      imageTaggingTextFieldLabel:
          Param.nullable(component['imageTaggingTextFieldLabel']),
      localPreview: Param.nullable(component['localPreview']),
      maxUploadSize:
          Param.nullable(component['maxUploadSize'], DoubleHelper.get),
      allowedExtensions: Param.nullable(component['allowedExtensions']),
    );
  }
}
