import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';

import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';

import 'MiImageCarousal.dart';

class MiImageCarouselBuilder implements IMiWidgetBuilder {
  static const componentName = 'imageCarousel';

  const MiImageCarouselBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiImageCarousel(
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
      imageUrls: Param.nullable<List, List>(component['imageUrls']),
      autoPlay: Param.nullable(component['autoPlay']),
      previewNextImage: Param.nullable(component['previewNextImage']),
      borderRadius: Param.nullable<double, num>(
          component['borderRadius'], DoubleHelper.get),
      aspectRatio: Param.nullable<double, num>(
          component['aspectRatio'], DoubleHelper.get),
      viewportFraction: Param.nullable<double, num>(
          component['viewportFraction'], DoubleHelper.get),
      enlargeFactor: Param.nullable<double, num>(
          component['enlargeFactor'], DoubleHelper.get),
    );
  }
}
