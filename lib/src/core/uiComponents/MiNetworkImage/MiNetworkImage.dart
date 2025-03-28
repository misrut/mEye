import 'dart:convert';

import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/utils/NetworkImageUtil.dart';

class MiNetworkImage extends MiStatelessWidget {
  final Param? imageUrl;
  final Param? base64Image;
  final Param<String, String>? assetPath;
  final Param<double, num>? borderRadius;

  const MiNetworkImage({
    super.key,
    super.cubit,
    super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.imageUrl,
    this.assetPath,
    this.borderRadius,
    this.base64Image,
  });

  MiNetworkImage.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? imageUrl,
    String? assetPath,
    num? borderRadius,
    String? base64Image,
  })  : imageUrl = Param(imageUrl),
        assetPath = Param(assetPath),
        borderRadius = Param(borderRadius, DoubleHelper.get),
        base64Image = Param(base64Image),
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
    var resolvedBorderRadius = resolveParam(borderRadius) ?? 0;
    var resolvedImageUrl = resolveParam(imageUrl);
    String? finalUrl;

    var resolvedBase64Image = resolveParam(base64Image);
    if (resolvedBase64Image is String && resolvedBase64Image.isNotEmpty) {
      Uint8List imageBytes = base64Decode(resolvedBase64Image);
      return ClipRRect(
        borderRadius: BorderRadius.circular(resolvedBorderRadius),
        child: Image.memory(
          imageBytes,
          fit: BoxFit.cover,
          errorBuilder: errorBuilder,
        ),
      );
    }
    if (resolvedImageUrl is List && resolvedImageUrl.isNotEmpty) {
      finalUrl = resolvedImageUrl[0];
    } else if (resolvedImageUrl is String) {
      finalUrl = resolvedImageUrl;
    }
    if (finalUrl != null) {
      finalUrl = ImageUrlUtil.resolve(
        url: finalUrl,
        baseUrl: context.read<APIRepository>().baseUrl,
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(resolvedBorderRadius),
        child: (kIsWeb)
            ? Image.network(
                finalUrl,
                loadingBuilder: loadingBuilder,
                errorBuilder: errorBuilder,
                fit: BoxFit.cover,
              )
            : FastCachedImage(
                url: finalUrl,
                loadingBuilder: (context, progress) => FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 0.5,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 0.5625,
                      child: CircularProgressIndicator(
                        value: progress.progressPercentage.value,
                        color: resolveColor('accent'),
                      ),
                    ),
                  ),
                ),
                errorBuilder: (context, url, error) =>
                    Image.asset("assets/error.png"),
                fit: BoxFit.cover,
              ),
      );
    }
    var resolvedAssetPath = resolveParam(assetPath);
    if (resolvedAssetPath != null) {
      return Image.asset(
        resolvedAssetPath,
        errorBuilder: errorBuilder,
        fit: BoxFit.cover,
      );
    }
    // TODO: apply similar logic in other widgets
    return null;
  }

  Widget loadingBuilder(
      BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
    if (loadingProgress == null) {
      return child;
    } else {
      return FractionallySizedBox(
        widthFactor: 0.6,
        heightFactor: 0.6,
        child: CircularProgressIndicator(
          color: resolveColor('accent'),
        ),
      );
    }
  }

  Widget errorBuilder(
      BuildContext context, Object? error, StackTrace? stackTrace) {
    return Image.asset("assets/error.png");
  }
}
