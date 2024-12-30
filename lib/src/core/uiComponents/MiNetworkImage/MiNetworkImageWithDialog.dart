import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

import 'ImageViewDialog.dart';

class MiNetworkImageWithDialog extends MiStatelessWidget {
  final Param<dynamic, dynamic>? imageUrl;
  final Param<double, num>? borderRadius;

  const MiNetworkImageWithDialog({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    required this.imageUrl,
    this.borderRadius,
  });

  MiNetworkImageWithDialog.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic imageUrl,
    num? borderRadius,
  })  : imageUrl = Param(imageUrl),
        borderRadius = Param(borderRadius, DoubleHelper.get),
        super(
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
        );

  @override
  Widget? buildWidget(BuildContext context) {
    var resolvedImageUrl = resolveParam(imageUrl);
    List imageUrls = [];
    if (resolvedImageUrl is List) {
      imageUrls = resolvedImageUrl;
    } else if (resolvedImageUrl is String) {
      imageUrls = [resolvedImageUrl];
    }
    if (imageUrls.isNotEmpty) {
      return GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return ImageViewDialog(
                cubit: cubit,
                imageList: imageUrls.cast<String>(),
              );
            },
          );
        },
        child: MiNetworkImage.internal(
          cubit: cubit,
          widgetArgs: widgetArgs,
          imageUrl: imageUrls[0],
          borderRadius: resolveParam(borderRadius),
        ),
      );
    }
    return null;
  }
}
