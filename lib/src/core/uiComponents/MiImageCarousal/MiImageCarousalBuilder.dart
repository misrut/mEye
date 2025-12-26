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
      imageUrls: ParamDeprecated.nullable<List, List>(component['imageUrls']),
      autoPlay: ParamDeprecated.nullable(component['autoPlay']),
      previewNextImage: ParamDeprecated.nullable(component['previewNextImage']),
      borderRadius: ParamDeprecated.nullable<double, num>(
          component['borderRadius'], DoubleHelper.get),
      aspectRatio: ParamDeprecated.nullable<double, num>(
          component['aspectRatio'], DoubleHelper.get),
      viewportFraction: ParamDeprecated.nullable<double, num>(
          component['viewportFraction'], DoubleHelper.get),
      enlargeFactor: ParamDeprecated.nullable<double, num>(
          component['enlargeFactor'], DoubleHelper.get),
    );
  }
}
